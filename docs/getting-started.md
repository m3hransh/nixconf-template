# Getting started

This takes about an hour, most of it downloading.

## 0. Optional: try it in a virtual machine first

Already on NixOS (or any Linux with Nix and KVM)? Run the whole desktop in a window, without
installing anything:

```bash
git clone https://github.com/<you>/<your-copy> ~/nixconf && cd ~/nixconf
nixos-rebuild build-vm --flake .#example      # or `nix build .#nixosConfigurations.example.config.virtualisation.vmVariant.system.build.vm`
./result/bin/run-example-vm                   # start it from the repository folder
```

You land in Hyprland as `alex` (password `test`). Try the keys from
[keybindings.md](keybindings.md); <kbd>Ctrl</kbd>+<kbd>Alt</kbd>+<kbd>G</kbd> releases the mouse.
Edit `hosts/example/settings.toml` (say `environment = "gnome"`), `git add`, build and start again.
In the VM, `vainfo` reports no hardware decoding (the VM has a virtual GPU) and
the first `nvim` start shows errors while plugins download (quit and reopen). Both are expected.
The VM keeps its disk in `example.qcow2`: delete it to start fresh. VM-only tweaks (password,
memory, 3D graphics) are in [`modules/nixos/vm.nix`](../modules/nixos/vm.nix); a real install
never uses them.

## 1. Install NixOS

1. Download the **graphical ISO** from https://nixos.org/download/ and write it to a USB stick
   (`dd`, Ventoy, balenaEtcher or Rufus).
2. Boot it and run the installer. Pick any desktop, it will be replaced. Use a real password:
   it is your login and `sudo` password.
3. Reboot into the new system and connect to the internet.

Already on NixOS? Skip this. On another Linux distribution or WSL? Install Nix with
`sh <(curl -L https://nixos.org/nix/install) --daemon`, open a new terminal, and continue: you
will get the user environment only (no desktop, no drivers).

## 2. Get your own copy of this repository

On GitHub, click **Use this template → Create a new repository**. You now have your own copy to
commit your changes to. Then on the machine:

```bash
nix-shell -p git
git clone https://github.com/<you>/<your-copy> ~/nixconf
cd ~/nixconf
```

`~/nixconf` is the expected place. Anywhere works: the wizard records where it is.

## 3. Run the wizard

```bash
./setup.sh
```

It detects what it can (GPU, laptop or not, timezone, keyboard, how the machine boots, the
NixOS version you installed) and asks:

| Question | Notes |
|---|---|
| Login name, full name, email | Name and email end up in your git commits |
| Host name | One folder `hosts/<name>/` per machine |
| Time zone, keyboard layout | `us,de` gives two layouts, <kbd>Alt</kbd>+<kbd>Shift</kbd> switches |
| Graphics card | `amd`, `nvidia`, `intel`, or `none` in a virtual machine |
| Laptop? | Adds battery and brightness to the bar, suspends when idle |
| Desktop | `hyprland` (tiling, keyboard driven), `gnome` (classic), `none` (server) |
| Browser, AI tools, local LLMs, video tools, Docker, VS Code, languages | All can be changed later |

It writes:

```
hosts/<hostname>/
├── settings.toml                 ← your answers; edit this from now on
└── hardware-configuration.nix    ← your disks and kernel modules (generated, do not edit)
```

and runs `git add` on them, because **Nix flakes ignore files that git does not track**.

## 4. Apply it

The wizard offers to do it. Otherwise:

```bash
sudo nixos-rebuild switch --flake ~/nixconf#<hostname>
```

The first build downloads several GB. When it finishes, reboot.

## 5. First login

- The login screen is text based (tuigreet). Type your password; Hyprland starts.
- <kbd>Super</kbd>+<kbd>Return</kbd> opens a terminal, <kbd>Super</kbd>+<kbd>D</kbd> the app launcher.
  All keys: [keybindings.md](keybindings.md).
- Several monitors? Run `nwg-displays`, arrange them, click Apply.
- Run `gh auth login` to connect GitHub (the bar then shows your notifications).
- Run `claude` and log in to Claude Code.
- Run `nvim` once: it installs its plugins on the first start. Errors may flash by while they
  download; wait for it to finish, quit with `:qa`, and the next start is clean.

## 6. Everyday use

```bash
nixconf          # open the config in Neovim
rebuild          # apply what you changed (shows a diff of packages first)
upgrade          # newest versions of everything, then apply
```

Commit your changes with git like any project: your whole system is now a repository you can
push, roll back, and clone onto your next machine.

Something broke? Every `rebuild` creates a new generation; the boot menu lists the previous
ones. See [troubleshooting.md](troubleshooting.md).

## Adding a second machine

Clone your repository on it and run `./setup.sh` there. It creates `hosts/<other-hostname>/`;
both machines share every module and keep their own settings. Commit and push from both.
