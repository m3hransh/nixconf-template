# GNOME: the easiest desktop if Hyprland feels like too much at first.
{
  pkgs,
  lib,
  settings,
  ...
}:
lib.mkIf (settings.hasDesktop && settings.desktop.environment == "gnome") {
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.udev.packages = [ pkgs.gnome-settings-daemon ];

  environment.gnome.excludePackages = with pkgs; [
    gnome-tour
    epiphany
    geary
  ];
  environment.systemPackages = with pkgs; [
    gnome-tweaks
    gnomeExtensions.appindicator
  ];
}
