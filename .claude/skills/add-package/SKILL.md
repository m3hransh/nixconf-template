---
name: add-package
description: Install a program for the user of this NixOS config. Use when the user asks to install, add or remove an application, CLI tool, font or language toolchain.
---

# Add (or remove) a package

1. **Find the exact nixpkgs name.** `nix search nixpkgs <words>` or
   `nix eval nixpkgs#<name>.meta.description`. Names with dots are fine (`kdePackages.kdenlive`).
   If several match, show the user the top 3 with descriptions and ask.

2. **Decide where it goes.**
   | The package is... | Put it in |
   |---|---|
   | wanted by this user only (most cases) | `hosts/<host>/settings.toml` → `[packages] home = [...]` |
   | a system service, driver or needs root | `[packages] system = [...]`, or a module if it needs options |
   | a language toolchain | `[features] languages`, if it is one of python/node/go/rust |
   | an AI agent CLI | `[features] aiExtras`, if it is in the list in `modules/home/ai.nix` |
   | something every user of the template should get | a module in `modules/home/`, see AGENTS.md rule 6 |

   Which host? List `hosts/*/settings.toml` (ignore `example*`). With exactly one real host,
   use it; otherwise ask.

3. **Programs with a Home Manager module** (`programs.<name>.enable`, check at
   https://home-manager-options.extranix.com) are better configured there than as a bare package
   when the user also wants settings for it. Mention this; do the simple thing unless asked.

4. Run `./scripts/check.sh`. A typo shows up as
   `there is no package called "..." in nixpkgs`.

5. Tell the user: what was added where, and to run `rebuild` to install it.
