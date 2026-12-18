# Settings reference

Each machine has `hosts/<name>/settings.toml`. Only write what differs from the default:
missing keys take the value from [`lib/defaults.nix`](../lib/defaults.nix).
After any change, run `rebuild`.

Invalid values stop the build with a message naming the file and the allowed values, before
anything on your system changes.

## `[user]`

| Key | Default | Meaning |
|---|---|---|
| `username` | (required) | Login name. Lowercase, no spaces. |
| `fullName` | `""` | Shown on the login screen and in git commits. |
| `email` | `""` | Used for git commits. |
| `configDir` | `~/nixconf` | Where this repository is cloned. Used by `rebuild` and to link the Neovim config. |
| `homeDirectory` | (`kind = "home"` only) | Your home folder on the other distribution, e.g. `/home/alex`. |

## `[system]`

| Key | Default | Meaning |
|---|---|---|
| `kind` | `"nixos"` | `"nixos"`: the whole machine. `"home"`: only your user, with Home Manager, on any Linux or WSL. |
| `arch` | `"x86_64-linux"` | `"aarch64-linux"` for ARM machines. |
| `hostname` | `"nixos"` | Network name of the machine. |
| `timezone` | `"UTC"` | List them with `timedatectl list-timezones`. |
| `locale` | `"en_US.UTF-8"` | Language and formats. |
| `keyboardLayout` | `"us"` | Several layouts: `"us,de"`. <kbd>Alt</kbd>+<kbd>Shift</kbd> switches. |
| `keyboardVariant` | `""` | One variant per layout, e.g. `",nodeadkeys"`. |
| `stateVersion` | `"26.05"` | **The NixOS version you first installed. Never change it**, not even when you upgrade: it keeps data formats of services (databases...) compatible. `setup.sh` reads it from your installer's config. |
| `boot` | `"uefi"` | `"bios"` for old machines, which also needs `grubDevice`. |
| `grubDevice` | `""` | BIOS only: the disk to install GRUB to, e.g. `"/dev/sda"`. |
| `gpu` | `"none"` | `"amd"`, `"nvidia"`, `"intel"` or `"none"`. Installs drivers and hardware video decoding, and picks the GPU build of Ollama. |
| `laptop` | `false` | Battery and brightness in the bar; suspend after 15 idle minutes. |

### `[system.nvidia]` (only with `gpu = "nvidia"`)

| Key | Default | Meaning |
|---|---|---|
| `open` | `true` | Open kernel module. Set `false` for cards older than GTX 16xx / RTX 20xx. |
| `prime` | `false` | Laptop with an integrated GPU plus NVIDIA. Apps use the integrated one; `nvidia-offload <app>` runs one on NVIDIA. |
| `intelBusId` / `amdgpuBusId` | `""` | Integrated GPU's bus ID (one of the two). |
| `nvidiaBusId` | `""` | From `lspci \| grep -E 'VGA\|3D'`: `01:00.0` is written `"PCI:1:0:0"` (decimal). |

## `[desktop]` (ignored with `kind = "home"`)

| Key | Default | Meaning |
|---|---|---|
| `environment` | `"hyprland"` | `"hyprland"`, `"gnome"` or `"none"` (no desktop at all, for servers). |
| `browser` | `"firefox"` | `"firefox"`, `"brave"`, `"google-chrome"` or `"chromium"`. Becomes the default for links. |
| `theme` | `"tokyo-night-dark"` | A base16 scheme name: browse the [gallery](https://tinted-theming.github.io/tinted-gallery/). Examples: `catppuccin-mocha`, `gruvbox-dark-hard`, `nord`, `rose-pine`. |
| `wallpaper` | `"assets/wallpaper.png"` | Path inside the repository. Add your image to `assets/` and `git add` it. |
| `font` | `"Intel One Mono"` | Font for applications. |
| `fontPackage` | `"intel-one-mono"` | Its nixpkgs package. |
| `monoFont` | `"JetBrainsMono Nerd Font"` | Font for the terminal and code. Nerd Fonts include the icons the tools use. |
| `monoFontPackage` | `"nerd-fonts.jetbrains-mono"` | Its nixpkgs package. |

## `[features]`

| Key | Default | Meaning |
|---|---|---|
| `ai` | `true` | Claude Code (`claude`). |
| `aiExtras` | `[]` | More agent CLIs: `"codex"`, `"opencode"`, `"github-copilot-cli"`, `"aider-chat"`. |
| `localLLM` | `false` | Ollama service on `127.0.0.1:11434`, using your GPU. Try `ollama run llama3.2`. |
| `videoEditing` | `true` | OBS Studio (virtual camera, background removal, key overlay), Kdenlive, Audacity. mpv, ffmpeg and codecs are always there on a desktop. |
| `docker` | `true` | Docker daemon; your user can use it without `sudo`. |
| `vscode` | `false` | VS Code (FHS build, so extensions with binaries work). <kbd>Super</kbd>+<kbd>C</kbd> opens it. |
| `languages` | `["python", "node"]` | Toolchains + language servers: `"python"` (uv, ruff, pyright), `"node"` (pnpm, TypeScript), `"go"`, `"rust"`. Nix, Lua, Bash and Markdown tooling are always installed. |

## `[packages]`

| Key | Default | Meaning |
|---|---|---|
| `home` | `[]` | Extra programs for your user. Any name from [search.nixos.org](https://search.nixos.org/packages), e.g. `["obsidian", "spotify", "gimp", "libreoffice"]`. Dotted names work: `"kdePackages.okular"`. |
| `system` | `[]` | Extra programs for every user of the machine. Rarely needed. |

## Beyond settings

Need something no setting covers? Create `hosts/<name>/extra.nix` (NixOS options) or
`hosts/<name>/extra-home.nix` (Home Manager options). They are picked up automatically. See
[customizing.md](customizing.md#escape-hatches).
