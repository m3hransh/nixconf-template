---
name: add-setting
description: Add a new option to settings.toml (a user-facing choice) and wire it into the modules. Use when a value is hard-coded but users would reasonably want to change it, or the user asks to make something configurable.
---

# Add a setting

A setting is a promise to every user of this template, so keep the set small and clear.

1. **Name and place it.** Pick the section: `user`, `system`, `desktop`, `features` or
   `packages`. camelCase, a noun or a yes/no (`laptop`, `localLLM`). Check the name is
   not already used in `lib/defaults.nix`.

2. **Default** in `lib/defaults.nix`, with a short comment listing the allowed values.
   The default must keep existing hosts behaving exactly as before.

3. **Validate** if there is a fixed set of values:
   - in `lib/default.nix`, with `oneOf' "<section>.<name>" [ ... ] s.<section>.<name>`, or
   - with an `assertions` entry in the module that uses it (message starts with `settings.toml:`).

4. **Use it** in the module(s): `settings.<section>.<name>`, usually with `lib.mkIf`.

5. **Document it**: a row in the right table in `docs/settings.md`; a commented line in
   `hosts/example/settings.toml` if many users will change it; a question in `setup.sh`
   only if most users must decide it on day one.

6. **Prove both values work**: `./scripts/check.sh` evaluates the default. For the other value,
   copy `hosts/example` to `hosts/zz-test`, change the setting, `git add` it, run
   `nix eval .#nixosConfigurations.zz-test.config.system.build.toplevel.drvPath`,
   then `git rm -r --cached hosts/zz-test && rm -r hosts/zz-test`.

7. Report the new setting with an example TOML line.
