# Theme settings that are valid for both the NixOS and the Home Manager Stylix modules.
# On NixOS, Home Manager inherits them; standalone Home Manager imports this file itself.
{
  pkgs,
  settings,
  getPackage,
  ...
}:
let
  d = settings.desktop;
  font = {
    name = d.font;
    package = getPackage pkgs d.fontPackage;
  };
in
{
  stylix = {
    enable = true;
    # nixos-unstable bumps its version number before Stylix does; the warning is noise there.
    enableReleaseChecks = false;
    # Only the programs named in stylix.targets get themed, so nothing changes by surprise.
    autoEnable = false;
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/${d.theme}.yaml";
    image = ../../${d.wallpaper};
    fonts = {
      serif = font;
      sansSerif = font;
      monospace = {
        name = d.monoFont;
        package = getPackage pkgs d.monoFontPackage;
      };
      emoji = {
        name = "Noto Color Emoji";
        package = pkgs.noto-fonts-color-emoji;
      };
      sizes = {
        terminal = 14;
        applications = 12;
        popups = 12;
        desktop = 12;
      };
    };
    cursor = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
      size = 22;
    };
  };
}
