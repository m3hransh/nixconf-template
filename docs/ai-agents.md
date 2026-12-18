# Working with AI agents

## On your system

| Tool | Setting | Start with |
|---|---|---|
| Claude Code | `features.ai = true` (default) | `claude` |
| Codex, OpenCode, GitHub Copilot CLI, Aider | `features.aiExtras = ["codex", ...]` | `codex`, `opencode`, `copilot`, `aider` |
| Ollama (local models on your GPU) | `features.localLLM = true` | `ollama run llama3.2` |
| CodeCompanion in Neovim | included in the Neovim config | <kbd>Space</kbd> <kbd>c</kbd> <kbd>o</kbd> |

Agents work best with the tools this config already installs: `rg`, `fd`, `jq`, `gh`, `git`,
direnv (per-project dev shells), and Docker.

Tip for projects: add a `flake.nix` with a dev shell and an `.envrc` containing `use flake`.
The agent then gets the exact compilers and tools the project needs, in every terminal.

## Letting agents edit this repository

The repository is built for it:

- [`AGENTS.md`](../AGENTS.md): the rules every agent reads first: where things go, what never
  to touch (secrets, `stateVersion`, hardware configs), how to validate.
- [`CLAUDE.md`](../CLAUDE.md): imports AGENTS.md for Claude Code.
- [`.claude/settings.json`](../.claude/settings.json): Claude Code may run the checks without
  asking, and is **denied** `sudo`, rebuilds, `nix flake update`, `git push` and reading
  `~/.ssh`, `~/.gnupg`, `.env` files.
- [`.claude/skills/`](../.claude/skills): `add-package`, `add-setting`, `explain-config`.
- [`scripts/check.sh`](../scripts/check.sh): the definition of done.

A typical session:

```
$ nixconf          # cd into the repo
$ claude
> install obsidian and libreoffice on this machine
  → edits hosts/<you>/settings.toml, runs ./scripts/check.sh, tells you to run `rebuild`
> why does my bar show a GPU module?
  → explain-config: settings.system.gpu = "amd" → waybar.nix → custom/gpu
> make the bar position configurable
  → add-setting: defaults.nix + waybar.nix + docs/settings.md, checks both values
$ rebuild          # you decide when it is applied
```

The agent never applies changes itself. Read the diff (`git diff`), then `rebuild`. If it
goes wrong, pick the previous generation in the boot menu, or `git revert` and `rebuild`.
