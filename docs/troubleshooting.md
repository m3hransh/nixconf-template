# Troubleshooting

## Roll back

Every `rebuild` makes a new **generation**; the old ones stay until garbage collection
(older than 14 days, keeping at least 5).

- System will not boot or the desktop is broken: reboot, pick an older entry in the boot menu.
- From a working terminal: `sudo nixos-rebuild switch --rollback`.
- Then fix or `git revert` the change and `rebuild`.

## Common errors

| Message | Cause and fix |
|---|---|
| `path '.../hosts/x/...' does not exist` or a new file is ignored | Flakes only see files git tracks: `git add` it. |
| `there is no package called "foo"` | Typo or wrong name in `[packages]`. Search https://search.nixos.org/packages. |
| `` `system.gpu` is "radeon", but it must be one of `` | Use one of the listed values. See [settings.md](settings.md). |
| `set user.username` | The host's settings.toml has no username. Run `./setup.sh` or fill it in. |
| `Existing file '~/.config/nvim' is in the way` | Only on `kind = "home"`: `rebuild` already passes `-b backup`; for the first run add `-b backup`. On NixOS it is renamed to `*.backup` automatically. |
| `experimental Nix feature 'flakes' is disabled` | First install only: `export NIX_CONFIG="experimental-features = nix-command flakes"`. Afterwards this config enables them. |
| Build is very slow / compiles a lot | nixos-unstable is sometimes ahead of the binary cache. Wait a day and `upgrade`, or keep your current `flake.lock`. |
| Black screen after login with NVIDIA | Try `system.nvidia.open = false` (older cards). Check `journalctl -b -1 -p err`. |
| No sound | `pavucontrol` → Output devices / Configuration tab. `wpctl status` lists devices. |
| Screen sharing does not work in the browser | Log out and in once after the first install (portals start with the session). |

## Inspect instead of guess

```bash
nix eval .#nixosConfigurations.<host>.config.services.ollama.enable
nix eval .#nixosConfigurations.<host>.config.home-manager.users.<user>.home.packages --apply 'map (p: p.name)'
journalctl -b -p err            # errors since boot
systemctl --failed              # failed services
```

Or ask an agent: `claude`, then *"explain why X happens"*.
