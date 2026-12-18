---
name: explain-config
description: Explain how part of this NixOS configuration works, where a behaviour comes from, or what a setting does. Use for "why does X happen", "where is Y configured", "how does this repo work" questions.
---

# Explain the configuration

The person asking is often learning Nix. Teach, do not only answer.

1. Find the source: start from the setting in `hosts/<host>/settings.toml` or `lib/defaults.nix`,
   then `grep -rn "settings.<section>.<name>" modules lib` to find the modules that read it.

2. Confirm with the real value instead of guessing, for example
   `nix eval .#nixosConfigurations.<host>.config.services.ollama.enable` or
   `nix eval .#nixosConfigurations.<host>.config.home-manager.users.<user>.programs.git.settings`.

3. Answer with:
   - a small diagram of the flow: `settings.toml key → module file:line → NixOS/Home Manager option → file or service on the machine`
   - the 2-5 lines of Nix that matter, with file paths
   - what to change if they want different behaviour (prefer a setting over editing a module)

4. Point to the relevant doc in `docs/` for more.
