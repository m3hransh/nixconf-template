# nixconf-template

[![check](../../actions/workflows/check.yml/badge.svg)](../../actions/workflows/check.yml)
[![NixOS unstable](https://img.shields.io/badge/NixOS-unstable-5277C3?logo=nixos&logoColor=white)](https://nixos.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A NixOS setup for developers that you configure **by answering a few questions**, not by learning Nix first.

- **Code**: Neovim (lazy.nvim, LSPs, treesitter, debugger), Ghostty, fish + starship, git + lazygit + gh, direnv
- **AI**: Claude Code out of the box. Optional: Codex, OpenCode, Copilot CLI, Aider, local LLMs with Ollama on your GPU
- **Video**: OBS Studio (with virtual camera and background removal), Kdenlive, Audacity, mpv, ffmpeg, all codecs and hardware decoding
- **Desktop**: Hyprland (tiling, keyboard driven) or GNOME, themed with Stylix
- **Agent-ready**: [`AGENTS.md`](AGENTS.md) teaches AI agents how to change this repository safely, with checks they must pass

Everything about your machine lives in one file:

```toml
# hosts/my-laptop/settings.toml
[user]
username = "alex"
email = "alex@example.com"

[system]
gpu = "nvidia"
laptop = true

[features]
ai = true
localLLM = true
languages = ["python", "rust"]

[packages]
home = ["obsidian", "spotify"]
```

## Quick start

**On NixOS** (fresh install from the [graphical ISO](https://nixos.org/download/) is fine):

```bash
nix-shell -p git                     # a fresh NixOS has no git yet
git clone https://github.com/<you>/<your-copy> ~/nixconf
cd ~/nixconf
./setup.sh                           # asks ~10 questions, detects GPU/laptop/timezone
```

The wizard writes `hosts/<hostname>/` and offers to apply it. Reboot, log in, press
<kbd>Super</kbd>+<kbd>Return</kbd> for a terminal. From then on:

| Command | Does |
|---|---|
| `rebuild` | apply your changes (shows a diff of what changes) |
| `upgrade` | update all software to the newest versions, then apply |
| `nixconf` | open this repository in Neovim |
| `claude` | start Claude Code |

**On Ubuntu, Fedora, Arch or WSL**: install [Nix](https://nixos.org/download/#download-nix), then run the same
`./setup.sh`. It configures only your user (shell, Neovim, git, AI tools) with Home Manager.

**Just curious?** Run it in a VM window first, nothing gets installed:
`nixos-rebuild build-vm --flake .#example && ./result/bin/run-example-vm` (password `test`).

Full walkthrough: [docs/getting-started.md](docs/getting-started.md).

## How it fits together

```
hosts/<name>/settings.toml          your choices (one folder per machine)
        │
        ▼
lib/  ── fills in defaults, checks values, finds every host
        │
        ├─► modules/nixos/   system: boot, GPU drivers, audio, Hyprland/GNOME, Docker, Ollama
        └─► modules/home/    you: shell, git, Neovim, terminal, AI CLIs, apps, Hyprland config
```

Each module reads `settings` and switches itself on or off. Read
[docs/architecture.md](docs/architecture.md) for the details.

## Documentation

| | |
|---|---|
| [Getting started](docs/getting-started.md) | Install NixOS, run the wizard, first boot, daily use |
| [Settings reference](docs/settings.md) | Every option in `settings.toml` |
| [Customizing](docs/customizing.md) | Packages, Neovim, keys, theme, several machines, escape hatches |
| [Key bindings](docs/keybindings.md) | Hyprland, Neovim, tmux |
| [Working with AI agents](docs/ai-agents.md) | Claude Code on your system, and letting agents edit this repo |
| [Architecture](docs/architecture.md) | How `settings.toml` becomes a system |
| [Troubleshooting](docs/troubleshooting.md) | Common errors and how to roll back |
| [Learning path](docs/learning-path.md) | Learn Nix through this repository, step by step |

## Letting an AI agent change your config

This repository is built to be edited by agents. Open it in Claude Code (`nixconf`, then
`claude`) and ask, for example, *"install obsidian"* or *"make the bar show battery time"*.
The agent follows [`AGENTS.md`](AGENTS.md): it edits the settings or modules,
runs `./scripts/check.sh` and tells you to `rebuild`. It is not allowed to apply changes or
touch secrets itself (see [`.claude/settings.json`](.claude/settings.json)).

## Credits

Extracted from [m3hransh/nixos-conf](https://github.com/m3hransh/nixos-conf), the daily
configuration this template is based on. Built on [NixOS](https://nixos.org),
[Home Manager](https://github.com/nix-community/home-manager), [Stylix](https://github.com/danth/stylix)
and [Hyprland](https://hypr.land).

MIT licensed: copy it, change it, make it yours.
