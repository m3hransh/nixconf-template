# Ghostty terminal. Edit terminal/ghostty/config for colours, padding, opacity.
{
  pkgs,
  lib,
  settings,
  ...
}:
lib.mkIf settings.hasDesktop {
  home.packages = [ pkgs.ghostty ];
  xdg.configFile."ghostty/config".text = ''
    font-family = ${settings.desktop.monoFont}
    ${builtins.readFile ./ghostty/config}
  '';
  xdg.configFile."ghostty/shaders".source = ./ghostty/shaders;
}
