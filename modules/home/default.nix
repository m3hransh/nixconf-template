# Your user environment, managed by Home Manager.
# On NixOS it is applied together with the system; with kind = "home" it runs on its own.
{
  pkgs,
  lib,
  settings,
  getPackage,
  ...
}:
{
  imports = [
    ./shell.nix
    ./git.nix
    ./neovim
    ./tmux.nix
    ./dev.nix
    ./ai.nix
    ./style.nix
    ./terminal
    ./media.nix
    ./apps.nix
    ./desktop/hyprland
  ];

  home = {
    inherit (settings.user) username homeDirectory;
    stateVersion = settings.system.stateVersion;
    packages = map (getPackage pkgs) settings.packages.home;
    sessionPath = [ "$HOME/.local/bin" ];
    sessionVariables.EDITOR = "nvim";
  };

  # On Ubuntu, Fedora, WSL...: integrate with the distribution (XDG paths, fonts, desktop files).
  targets.genericLinux.enable = settings.system.kind == "home";
  nixpkgs.config = lib.mkIf (settings.system.kind == "home") { allowUnfree = true; };

  # nixos-unstable bumps its version number before Home Manager does; the warning is noise there.
  home.enableNixpkgsReleaseCheck = false;

  programs.home-manager.enable = true;
}
