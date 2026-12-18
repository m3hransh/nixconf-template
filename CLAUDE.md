@AGENTS.md

## Claude Code specifics

- Project skills in `.claude/skills/`: `add-package`, `add-setting`, `explain-config`. Use them.
- `.claude/settings.json` allows the safe checks without prompting and denies rebuilds, `sudo`
  and reading secrets. Do not try to work around a denied command: tell the user to run it.
- Before a change touching several modules, show the user a short plan first.
- When you explain something, draw the data flow (settings.toml → module → result): the
  people using this repository are learning how Nix fits together.
