{
  lib,
  settings,
  ...
}:
lib.mkIf settings.features.docker {
  virtualisation.docker.enable = true;
  users.users.${settings.user.username}.extraGroups = [ "docker" ];
}
