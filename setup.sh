#!/usr/bin/env bash
# Answers are assigned through `printf -v` in ask/choose/yesno, which shellcheck cannot follow.
# shellcheck disable=SC2154
# Interactive setup: asks a few questions, writes hosts/<hostname>/settings.toml,
# copies this machine's hardware configuration, and optionally applies it.
#
#   ./setup.sh                 ask everything (defaults are detected from this machine)
#   ./setup.sh --yes           accept every detected default without asking
#   ./setup.sh --no-switch     write the files but do not apply them
#   ./setup.sh --install /mnt  (experimental) from the installer ISO: install onto the disks at /mnt
#
# It never deletes anything. Without --install it only writes inside this repository.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO"

# A fresh NixOS has no git; flakes need it. Re-run this script with git available.
if ! command -v git >/dev/null 2>&1; then
  exec nix-shell -p git --run "$(printf '%q ' "$0" "$@")"
fi
# Flakes are not switched on yet on a fresh install; this configuration turns them on for good.
export NIX_CONFIG="experimental-features = nix-command flakes"

ASSUME_YES=0
NO_SWITCH=0
ROOT="" # set by --install: the new system's disks are mounted here
while (($#)); do
  case "$1" in
    -y | --yes) ASSUME_YES=1 ;;
    --no-switch) NO_SWITCH=1 ;;
    --install)
      ROOT=${2:-}
      shift
      ;;
    -h | --help)
      sed -n '4,12p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown option: $1 (try --help)" >&2
      exit 1
      ;;
  esac
  shift
done

bold=$'\e[1m' dim=$'\e[2m' green=$'\e[32m' yellow=$'\e[33m' red=$'\e[31m' reset=$'\e[0m'
say() { printf '%s\n' "$*"; }
step() { printf '\n%s==> %s%s\n' "$bold" "$*" "$reset"; }
warn() { printf '%s! %s%s\n' "$yellow" "$*" "$reset"; }
die() {
  printf '%sError: %s%s\n' "$red" "$*" "$reset" >&2
  exit 1
}

# ask VAR "Question" "default"
ask() {
  # Names start with __ so they never shadow the caller's variable.
  local __var=$1 __question=$2 __default=${3-} __input=""
  if ((ASSUME_YES)); then
    printf -v "$__var" '%s' "$__default"
    return
  fi
  read -r -p "$__question ${dim}[$__default]${reset} " __input </dev/tty || true
  printf -v "$__var" '%s' "${__input:-$__default}"
}

# choose VAR "Question" default option1 option2 ...
choose() {
  local __cvar=$1 question=$2 default=$3
  shift 3
  local options=("$@") answer=""
  while true; do
    ask answer "$question ($(
      IFS=/
      echo "${options[*]}"
    ))" "$default"
    for o in "${options[@]}"; do
      if [[ $answer == "$o" ]]; then
        printf -v "$__cvar" '%s' "$answer"
        return
      fi
    done
    warn "Please type one of: ${options[*]}"
  done
}

# yesno VAR "Question" true|false
yesno() {
  local __yvar=$1 question=$2 default=$3 answer="" d
  [[ $default == true ]] && d=y || d=n
  while true; do
    ask answer "$question (y/n)" "$d"
    case "${answer,,}" in
      y | yes)
        printf -v "$__yvar" true
        return
        ;;
      n | no)
        printf -v "$__yvar" false
        return
        ;;
    esac
    warn "Please answer y or n"
  done
}

toml_list() { # "a b c" -> ["a", "b", "c"]
  local out="" item
  for item in $1; do out+="${out:+, }\"$item\""; done
  printf '[%s]' "$out"
}

# ─── Detect ──────────────────────────────────────────────────────────────────
is_nixos=false
[[ -e /etc/NIXOS ]] && is_nixos=true

det_user=${USER:-$(id -un)}
det_name=$(getent passwd "$det_user" | cut -d: -f5 | cut -d, -f1)

if [[ -n $ROOT ]]; then
  # Installing from the live ISO: the person at the keyboard is "root" or "nixos", not the
  # user to create, and the hardware to describe is mounted under $ROOT.
  ((EUID == 0)) || die "--install must run as root (sudo -i first)"
  $is_nixos || die "--install runs from the NixOS installer ISO"
  mountpoint -q "$ROOT" || die "$ROOT is not mounted; partition, format and mount the disk first (docs/getting-started.md)"
  det_user="" det_name=""
fi
det_email=$(git config --global user.email 2>/dev/null || true)
det_host=$(hostname 2>/dev/null || cat /etc/hostname 2>/dev/null || echo nixos)
det_tz=$(timedatectl show -p Timezone --value 2>/dev/null || echo UTC)
det_kb=$(localectl status 2>/dev/null | awk -F': ' '/X11 Layout/ {print $2}' || true)
det_kb=${det_kb:-us}

det_boot=uefi
[[ -d /sys/firmware/efi ]] || det_boot=bios

det_gpu=none
if command -v lspci >/dev/null 2>&1; then
  vga=$(lspci | grep -Ei 'vga|3d|display' || true)
else
  vga=$(cat /sys/class/drm/card*/device/vendor 2>/dev/null | sed 's/0x10de/NVIDIA/;s/0x1002/AMD/;s/0x8086/Intel/' || true)
fi
if grep -qi nvidia <<<"$vga"; then
  det_gpu=nvidia
elif grep -qiE 'amd|ati|radeon' <<<"$vga"; then
  det_gpu=amd
elif grep -qi intel <<<"$vga"; then
  det_gpu=intel
fi

det_laptop=false
compgen -G "/sys/class/power_supply/BAT*" >/dev/null && det_laptop=true

# The NixOS release you installed. Taken from the installer's config, because
# stateVersion must stay at the version of the first install.
det_state=""
if [[ -f /etc/nixos/configuration.nix ]]; then
  det_state=$(grep -oP 'system\.stateVersion\s*=\s*"\K[0-9.]+' /etc/nixos/configuration.nix || true)
fi
if [[ -z $det_state ]] && command -v nixos-version >/dev/null; then
  det_state=$(nixos-version | cut -d. -f1,2)
fi
det_state=${det_state:-26.05}

# ─── Ask ─────────────────────────────────────────────────────────────────────
cat <<EOF
${bold}NixOS developer setup${reset}
Answer a few questions; press Enter to keep the value in [brackets].
Everything ends up in one file you can edit later: hosts/<hostname>/settings.toml
EOF

step "About you"
ask username "Login name:" "$det_user"
[[ -n $username ]] || die "a login name is needed"
[[ $username =~ ^[a-z_][a-z0-9_-]*$ ]] || die "login names are lowercase letters, digits, - and _"
ask fullname "Full name (for git commits):" "${det_name:-$username}"
ask email "Email (for git commits):" "${det_email:-$username@example.com}"

step "This machine"
if $is_nixos; then
  kind=nixos
  say "Running on NixOS: the whole system will be configured."
else
  kind=home
  say "Not NixOS: only your user environment (shell, Neovim, git, AI tools) will be configured with Home Manager."
fi
ask hostname "Host name (a folder hosts/<name> is created):" "$det_host"
[[ $hostname =~ ^[A-Za-z0-9][A-Za-z0-9-]*$ ]] || die "host names are letters, digits and -"
host_dir="hosts/$hostname"

config_dir="$REPO"
# When installing, the repository is copied into the new system's home folder at the end.
[[ -n $ROOT ]] && config_dir="/home/$username/nixconf"

if [[ $kind == nixos ]]; then
  ask timezone "Time zone:" "$det_tz"
  ask kblayout "Keyboard layout(s), e.g. us or us,de:" "$det_kb"
  choose gpu "Graphics card" "$det_gpu" amd nvidia intel none
  yesno laptop "Is this a laptop?" "$det_laptop"

  nvidia_block=""
  if [[ $gpu == nvidia ]]; then
    prime=false
    if $laptop && grep -qiE 'intel|amd' <<<"$(grep -vi nvidia <<<"$vga")"; then
      yesno prime "This laptop has a second, integrated GPU. Use NVIDIA PRIME offload?" true
    fi
    yesno nv_open "Is the card a GTX 16xx / RTX 20xx or newer (open driver)?" true
    nvidia_block=$'\n[system.nvidia]\n'"open = $nv_open"$'\n'"prime = $prime"$'\n'
    if [[ $prime == true ]]; then
      say "${dim}Bus IDs from lspci:${reset}"
      lspci | grep -Ei 'vga|3d' || true
      say "${dim}Write them as PCI:<bus>:<device>:<function> in decimal, e.g. 01:00.0 -> PCI:1:0:0${reset}"
      ask nv_bus "NVIDIA bus ID:" "PCI:1:0:0"
      if grep -qi intel <<<"$vga"; then
        ask igpu_bus "Intel bus ID:" "PCI:0:2:0"
        nvidia_block+="intelBusId = \"$igpu_bus\""$'\n'
      else
        ask igpu_bus "AMD integrated GPU bus ID:" "PCI:6:0:0"
        nvidia_block+="amdgpuBusId = \"$igpu_bus\""$'\n'
      fi
      nvidia_block+="nvidiaBusId = \"$nv_bus\""$'\n'
    fi
  fi

  step "Desktop"
  choose desktop "Desktop (hyprland = tiling, keyboard driven; gnome = classic)" hyprland hyprland gnome none
  choose browser "Web browser" firefox firefox brave google-chrome chromium

  grub_device=""
  if [[ $det_boot == bios ]]; then
    warn "This machine boots in legacy BIOS mode; GRUB needs the disk to install to."
    lsblk -dno NAME,SIZE,MODEL | sed 's/^/    /'
    ask grub_device "Boot disk:" "/dev/sda"
  fi
fi

step "Tools"
yesno ai "Install Claude Code (AI coding agent)?" true
ask ai_extras "More agent CLIs, space separated (codex opencode github-copilot-cli aider-chat), or empty:" ""
local_llm=false
video=false
docker=true
vscode=false
if [[ $kind == nixos ]]; then
  yesno local_llm "Run local LLMs with Ollama?" false
  if [[ $desktop != none ]]; then
    yesno video "Video tools: Kdenlive, OBS Studio, Audacity?" true
    yesno vscode "VS Code (next to Neovim)?" false
  fi
  yesno docker "Docker?" true
fi
ask languages "Languages, space separated (python node go rust):" "python node"

# ─── Write ───────────────────────────────────────────────────────────────────
step "Writing $host_dir"
if [[ -e $host_dir/settings.toml ]]; then
  backup="$host_dir/settings.toml.$(date +%Y%m%d-%H%M%S).bak"
  cp "$host_dir/settings.toml" "$backup"
  warn "$host_dir/settings.toml existed; the old one is saved as $backup"
fi
mkdir -p "$host_dir"

{
  cat <<EOF
# Settings for "$hostname", written by ./setup.sh on $(date +%F).
# Every setting is explained in docs/settings.md; defaults are in lib/defaults.nix.
# After editing, apply with:  rebuild

[user]
username  = "$username"
fullName  = "$fullname"
email     = "$email"
configDir = "$config_dir"
EOF
  if [[ $kind == home ]]; then
    printf 'homeDirectory = "%s"\n' "$HOME"
  fi
  printf '\n[system]\nkind = "%s"\n' "$kind"
  if [[ $kind == nixos ]]; then
    cat <<EOF
hostname = "$hostname"
timezone = "$timezone"
keyboardLayout = "$kblayout"
stateVersion = "$det_state"    # the NixOS version first installed here: never change it
boot = "$det_boot"
EOF
    [[ -n $grub_device ]] && printf 'grubDevice = "%s"\n' "$grub_device"
    cat <<EOF
gpu = "$gpu"
laptop = $laptop
$nvidia_block
[desktop]
environment = "$desktop"
browser = "$browser"
theme = "tokyo-night-dark"
wallpaper = "assets/wallpaper.png"
EOF
  fi
  cat <<EOF

[features]
ai = $ai
aiExtras = $(toml_list "$ai_extras")
localLLM = $local_llm
videoEditing = $video
docker = $docker
vscode = $vscode
languages = $(toml_list "$languages")

[packages]
# Any name from https://search.nixos.org/packages
system = []
home = []
EOF
} >"$host_dir/settings.toml"
say "${green}✓${reset} $host_dir/settings.toml"

if [[ $kind == nixos ]]; then
  if [[ -e $host_dir/hardware-configuration.nix ]]; then
    say "${green}✓${reset} $host_dir/hardware-configuration.nix already exists, kept"
  else
    nixos-generate-config ${ROOT:+--root "$ROOT"} --show-hardware-config >"$host_dir/hardware-configuration.nix"
    say "${green}✓${reset} $host_dir/hardware-configuration.nix (disks, kernel modules of this machine)"
  fi
fi

# Flakes only see files that git knows about.
if [[ ! -d .git ]]; then
  git init -q -b main
fi
git add "$host_dir"
say "${green}✓${reset} added $host_dir to git (flakes ignore untracked files)"

# ─── Apply ───────────────────────────────────────────────────────────────────
if [[ -n $ROOT ]]; then
  # --no-root-passwd: root stays locked; your user gets sudo (the wheel group).
  apply=(nixos-install --flake "$REPO#$hostname" --root "$ROOT" --no-root-passwd)
elif [[ $kind == nixos ]]; then
  apply=(sudo NIX_CONFIG="$NIX_CONFIG" nixos-rebuild switch --flake "$REPO#$hostname")
else
  apply=(nix run home-manager -- switch --flake "$REPO#$hostname" -b backup)
fi

step "Ready"
cat <<EOF
Review the file if you like:  ${bold}$host_dir/settings.toml${reset}
Then apply it with:
    ${bold}$(printf '%q ' "${apply[@]}")${reset}
The first run downloads a few GB and takes a while. Afterwards, use ${bold}rebuild${reset}.
EOF

if ((NO_SWITCH)); then exit 0; fi
yesno go "Apply it now?" "$([[ -n $ROOT ]] && echo true || echo false)"
if [[ $go == true ]]; then
  "${apply[@]}"
  if [[ -n $ROOT ]]; then
    step "Copying this repository to $config_dir on the new system"
    mkdir -p "$ROOT/home/$username"
    cp -a "$REPO" "$ROOT$config_dir"
    nixos-enter --root "$ROOT" -c "chown -R $username:users /home/$username"
    step "Choose the password for $username (login and sudo)"
    until nixos-enter --root "$ROOT" -c "passwd $username"; do warn "Try again"; done
    step "Done"
    say "Type ${bold}reboot${reset} and remove the installation media. Log in as $username."
    exit 0
  fi
  step "Done"
  if [[ $kind == nixos ]]; then
    say "Reboot, log in, and press SUPER+Return for a terminal. Next: docs/getting-started.md"
  else
    say "Open a new terminal. Next: docs/getting-started.md"
  fi
fi
