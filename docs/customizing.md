# Customizing

Rule of thumb: **change a setting if one exists, otherwise a module, otherwise an escape hatch.**
After every change: `rebuild`. To undo: revert the file with git and `rebuild` again.

## Install a program

Find its name at https://search.nixos.org/packages, add it to your host:

```toml
[packages]
home = ["obsidian", "telegram-desktop", "gimp"]
```

Try something without installing it: `nix shell nixpkgs#cowsay -c cowsay hi`.

## Neovim

The Lua config is in [`modules/home/neovim/config/`](../modules/home/neovim/config) and
`~/.config/nvim` *links* to it. Edit, restart nvim, done: no rebuild needed. Commit the changes
(including `lazy-lock.json`, which pins plugin versions).

Language servers come from Nix (see `modules/home/dev.nix` and `[features] languages`).
Mason also works for anything missing, because `nix-ld` lets downloaded binaries run.

Prefer your own Neovim config? Replace the contents of the `config/` folder with it.

## Hyprland: keys, look, window rules

Edit [`modules/home/desktop/hyprland/hyprland.lua`](../modules/home/desktop/hyprland/hyprland.lua)
and `rebuild`. The values from `settings.toml` (`settings.terminal`, `settings.browser`...) are
defined just above it. Useful while experimenting: `hyprctl clients` shows window classes for
rules; <kbd>Super</kbd>+<kbd>Shift</kbd>+<kbd>R</kbd> reloads.

The bar is [`waybar.nix`](../modules/home/desktop/hyprland/waybar.nix) (modules) and
[`waybar.css`](../modules/home/desktop/hyprland/waybar.css) (looks).

## Theme, wallpaper, fonts

```toml
[desktop]
theme = "catppuccin-mocha"
wallpaper = "assets/my-wallpaper.jpg"   # git add it!
```

Stylix recolours GTK/Qt apps, Hyprland, the lock screen, bat, btop, fzf, lazygit, yazi and
starship. Which ones is listed in [`modules/home/style.nix`](../modules/home/style.nix).
Ghostty, Neovim, Waybar and tmux keep their own colours (see their config files).

## Several machines

Run `./setup.sh` on each. You get `hosts/laptop/`, `hosts/desktop/`... sharing every module.
Settings that differ per machine go in each `settings.toml`. A change to a module affects all
machines at their next `rebuild`.

## Escape hatches

For something that only one machine needs, and no setting covers:

- `hosts/<name>/extra.nix`: any NixOS option.
  ```nix
  { pkgs, ... }:
  {
    services.tailscale.enable = true;
    networking.firewall.allowedTCPPorts = [ 8080 ];
  }
  ```
- `hosts/<name>/extra-home.nix`: any Home Manager option.
  ```nix
  { ... }:
  {
    programs.git.settings.core.editor = "nvim";
  }
  ```

They are loaded automatically when they exist. `git add` them.

If every user of this template would want it, make it a module (or a setting) instead. See
[AGENTS.md](../AGENTS.md#recipes), or ask an agent to do it with the `add-setting` skill.

## Secrets

Never commit passwords, API keys or VPN configs, even in a private repository. Options:

- Keep them in files outside the repository (`~/.config/...`) and point programs at them.
- Encrypt them in the repository with [sops-nix](https://github.com/Mic92/sops-nix).

## Getting updates from the template

Add it as a second remote and merge from time to time:

```bash
git remote add template https://github.com/m3hransh/nixconf-template
git fetch template
# "Use this template" starts a fresh history, so the first merge needs the flag:
git merge template/main --allow-unrelated-histories
```

Your `hosts/<name>/` folder never conflicts (the template only has examples). Conflicts, if
any, are in modules you changed yourself.

```bash
git merge template/main      # later merges
```
