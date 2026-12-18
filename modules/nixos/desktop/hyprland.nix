# Hyprland (tiling Wayland compositor), started by UWSM from a text login screen (tuigreet).
# The per-user Hyprland config (keys, bar, launcher) is in modules/home/desktop/hyprland.
{
  pkgs,
  lib,
  settings,
  ...
}:
lib.mkIf (settings.hasDesktop && settings.desktop.environment == "hyprland") {
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --cmd 'uwsm start hyprland-uwsm.desktop'";
      user = "greeter";
    };
  };
  # Keep boot messages from printing over the login screen.
  systemd.services.greetd.serviceConfig = {
    Type = "idle";
    StandardInput = "tty";
    StandardOutput = "tty";
    StandardError = "journal";
    TTYReset = true;
    TTYVHangup = true;
    TTYVTDisallocate = true;
  };

  security.pam.services.hyprlock = { };
  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true; # stores passwords for browsers, VS Code, gh
  programs.seahorse.enable = true;
  services.blueman.enable = true;

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ]; # file pickers; Hyprland adds its own for screen sharing
    config.common.default = "*";
  };

  environment.sessionVariables.NIXOS_OZONE_WL = "1"; # Electron/Chromium apps run on Wayland
}
