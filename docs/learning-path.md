# Learning path

Learn Nix by changing your own system, one small step at a time. Each step is a short session
(and an episode of the accompanying video series).

| # | Topic | Do this | Files to read |
|---|---|---|---|
| 1 | Why NixOS | Install NixOS, run `./setup.sh`, `rebuild` | [getting-started.md](getting-started.md) |
| 2 | Your machine as a file | Change `theme`, add a package, `rebuild`, roll back from the boot menu | `hosts/<you>/settings.toml`, [settings.md](settings.md) |
| 3 | The Nix language in 20 minutes | `nix repl`, then `:lf .` and explore `nixosConfigurations` | [`lib/defaults.nix`](../lib/defaults.nix) |
| 4 | Flakes and the lock file | `nix flake metadata`, `upgrade`, compare with `nvd diff` | [`flake.nix`](../flake.nix), `flake.lock` |
| 5 | Modules and options | Follow `features.docker` from TOML to `virtualisation.docker` | [`modules/nixos/docker.nix`](../modules/nixos/docker.nix), [architecture.md](architecture.md) |
| 6 | Home Manager | Change a git or fish setting; see the generated files in `~/.config` | [`modules/home/`](../modules/home) |
| 7 | Hyprland workflow | Learn the keys, add a window rule, a bind, a bar module | [keybindings.md](keybindings.md), `hyprland.lua` |
| 8 | Neovim as an IDE | LSP, telescope, git, debugger; edit the Lua live | `modules/home/neovim/config/` |
| 9 | Dev shells per project | `flake.nix` + `.envrc` with `use flake` in a project | [`modules/home/shell.nix`](../modules/home/shell.nix) (direnv) |
| 10 | AI agents on NixOS | Claude Code, Ollama on your GPU | [ai-agents.md](ai-agents.md) |
| 11 | Let an agent maintain your config | Add a setting with Claude Code; read AGENTS.md and the checks | [AGENTS.md](../AGENTS.md), `.claude/` |
| 12 | Recording and editing | OBS virtual camera, background removal, Kdenlive, ffmpeg tricks | [`modules/home/media.nix`](../modules/home/media.nix) |
| 13 | Several machines and WSL | Second host, `kind = "home"` on a work laptop | `hosts/example-wsl/` |

Good references along the way: [nix.dev](https://nix.dev), [NixOS & Flakes Book](https://nixos-and-flakes.thiscute.world),
[NixOS option search](https://search.nixos.org/options), [Home Manager options](https://home-manager-options.extranix.com).
