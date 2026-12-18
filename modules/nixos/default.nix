# System-level modules. Each file covers one topic and reads `settings`
# (from hosts/<name>/settings.toml) to decide what to turn on.
{
  imports = [
    ./core.nix
    ./audio.nix
    ./gpu.nix
    ./media.nix
    ./docker.nix
    ./ai.nix
    ./style.nix
    ./desktop/hyprland.nix
    ./desktop/gnome.nix
    ./vm.nix
  ];
}
