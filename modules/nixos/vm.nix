# Settings that apply ONLY to `nixos-rebuild build-vm` (a throwaway QEMU VM of this config).
# A real install never sees them. Try any host without installing it:
#
#   cd <this repository>
#   nixos-rebuild build-vm --flake .#example && ./result/bin/run-example-vm
#
# Log in as your user with the password "test". Delete ./<hostname>.qcow2 to start fresh.
{
  lib,
  settings,
  ...
}:
let
  inherit (settings.user) username configDir;
  desktop = settings.desktop.environment;
in
{
  virtualisation.vmVariant = {
    users.users.${username}.initialPassword = "test";

    virtualisation = {
      memorySize = 8192; # MiB
      cores = 4;
      diskSize = 20480; # MiB, holds what you install inside the VM
      # 3D acceleration through the host GPU (virgl): Hyprland needs it.
      qemu.options = [
        "-device virtio-vga-gl"
        "-display gtk,gl=on"
      ];
      # The folder you start the VM from (this repository) appears inside the VM where
      # settings.toml says it lives, so the linked Neovim config works there too.
      # `source` is expanded by the VM's start script after it has cd'ed into a temporary folder,
      # so $OLDPWD is the folder you started it from. Set NIXCONF_DIR to share another folder.
      # Writable: lazy.nvim updates its lock file, and edits made in the VM land in the repository.
      sharedDirectories.nixconf = {
        source = "\${NIXCONF_DIR:-$OLDPWD}";
        target = configDir;
        writable = true;
      };
    };

    # Skip the login screen.
    services.greetd.settings.initial_session = lib.mkIf (desktop == "hyprland") {
      command = "uwsm start hyprland-uwsm.desktop";
      user = username;
    };
    services.displayManager.autoLogin = lib.mkIf (desktop == "gnome") {
      enable = true;
      user = username;
    };
  };
}
