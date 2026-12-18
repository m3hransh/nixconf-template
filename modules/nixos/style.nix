# Colours, wallpaper, fonts and cursor for the whole system with Stylix.
# Shared with Home Manager: see modules/shared/stylix.nix.
{ settings, ... }:
{
  imports = [ ../shared/stylix.nix ];
  stylix.targets.console.enable = true;
  stylix.targets.gnome.enable = settings.desktop.environment == "gnome";
}
