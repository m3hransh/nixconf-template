# Which programs Stylix themes (colours from settings.desktop.theme).
{
  pkgs,
  lib,
  settings,
  ...
}:
{
  stylix.targets = {
    bat.enable = true;
    btop.enable = true;
    fzf.enable = true;
    lazygit.enable = true;
    yazi.enable = true;
    starship.enable = true;
    tmux.enable = false; # tmux.nix uses the catppuccin plugin
  }
  // lib.optionalAttrs settings.hasDesktop {
    gtk.enable = true;
    qt.enable = true;
    zathura.enable = true;
    hyprland.enable = true;
    hyprlock.enable = true;
    hyprland.hyprpaper.enable = true;
    mpv.enable = true;
  };

  stylix.icons = lib.mkIf settings.hasDesktop {
    enable = true;
    package = pkgs.papirus-icon-theme;
    dark = "Papirus-Dark";
  };
}
