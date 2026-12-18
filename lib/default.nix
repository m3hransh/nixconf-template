# Helpers that turn hosts/<name>/settings.toml into a NixOS or Home Manager configuration.
#
#   settings.toml ──► fromTOML ──► merged over ./defaults.nix ──► validate ──► `settings`
#                                                                                │
#               every module receives it as an argument: { settings, ... }: ◄────┘
{ inputs, lib }:
let
  defaults = import ./defaults.nix;

  oneOf =
    file: path: allowed: value:
    if builtins.elem value allowed then
      value
    else
      throw ''

        ${file}: `${path}` is "${toString value}", but it must be one of: ${lib.concatStringsSep ", " allowed}.
      '';

  # Turn the TOML into the attribute set every module receives as `settings`.
  loadSettings =
    name: dir:
    let
      raw = builtins.fromTOML (builtins.readFile (dir + "/settings.toml"));
      oneOf' = oneOf "hosts/${name}/settings.toml";
      s = lib.recursiveUpdate defaults raw;
      username = s.user.username;
      home = if s.system.kind == "home" then s.user.homeDirectory else "/home/${username}";
    in
    if username == "" || username == "CHANGE-ME" then
      throw ''

        hosts/${name}/settings.toml: set `user.username` (run ./setup.sh to fill it in for you).
      ''
    else
      lib.recursiveUpdate s {
        host = name;
        hostDir = dir;
        system.kind = oneOf' "system.kind" [ "nixos" "home" ] s.system.kind;
        system.boot = oneOf' "system.boot" [ "uefi" "bios" ] s.system.boot;
        system.gpu = oneOf' "system.gpu" [ "amd" "nvidia" "intel" "none" ] s.system.gpu;
        desktop.environment = oneOf' "desktop.environment" [
          "hyprland"
          "gnome"
          "none"
        ] s.desktop.environment;
        desktop.browser = oneOf' "desktop.browser" [
          "firefox"
          "brave"
          "google-chrome"
          "chromium"
        ] s.desktop.browser;
        user.homeDirectory = home;
        # Where this repository lives on disk. Neovim's config is linked from here so
        # you can edit it without rebuilding.
        user.configDir = if s.user.configDir == "" then "${home}/nixconf" else s.user.configDir;
        # Desktop programs make no sense on a server or in WSL.
        hasDesktop = s.system.kind == "nixos" && s.desktop.environment != "none";
      };

  # "fishPlugins.done" -> pkgs.fishPlugins.done, with a readable error for typos.
  # Package names come from settings.toml, so a typo gets a message that says where to look.
  getPackage =
    pkgs: name:
    let
      path = lib.splitString "." name;
    in
    if lib.hasAttrByPath path pkgs then
      lib.getAttrFromPath path pkgs
    else
      throw ''

        settings.toml: there is no package called "${name}" in nixpkgs.
        Search for the right name at https://search.nixos.org/packages?query=${name}
      '';

  specialArgsFor = settings: {
    inherit inputs settings;
    # Package names come from settings.toml, so a typo gets a message that says where to look.
    inherit getPackage;
  };
in
{
  inherit loadSettings getPackage;

  discoverHosts =
    hostsDir:
    let
      entries = builtins.readDir hostsDir;
      isHost =
        name: type: type == "directory" && builtins.pathExists (hostsDir + "/${name}/settings.toml");
    in
    lib.mapAttrs (
      name: _:
      let
        dir = hostsDir + "/${name}";
      in
      {
        inherit name;
        # Read without validating, so a mistake in one host's settings only breaks that host.
        kind =
          ((builtins.fromTOML (builtins.readFile (dir + "/settings.toml"))).system or { }).kind or "nixos";
        settings = loadSettings name dir;
      }
    ) (lib.filterAttrs isHost entries);

  mkNixos =
    { settings, ... }:
    lib.nixosSystem {
      specialArgs = specialArgsFor settings;
      modules = [
        { nixpkgs.hostPlatform = settings.system.arch; }
        inputs.stylix.nixosModules.stylix
        inputs.home-manager.nixosModules.home-manager
        ../modules/nixos
        (settings.hostDir + "/hardware-configuration.nix")
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            # An existing ~/.config/nvim etc. is renamed to *.backup instead of failing the switch.
            backupFileExtension = "backup";
            extraSpecialArgs = specialArgsFor settings;
            users.${settings.user.username}.imports = [
              ../modules/home
            ]
            ++ lib.optional (builtins.pathExists (settings.hostDir + "/extra-home.nix")) (
              settings.hostDir + "/extra-home.nix"
            );
          };
        }
      ]
      # Optional escape hatch: plain NixOS options for this machine only.
      ++ lib.optional (builtins.pathExists (settings.hostDir + "/extra.nix")) (
        settings.hostDir + "/extra.nix"
      );
    };

  mkHome =
    { settings, ... }:
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = import inputs.nixpkgs {
        system = settings.system.arch;
        config.allowUnfree = true;
      };
      extraSpecialArgs = specialArgsFor settings;
      modules = [
        inputs.stylix.homeModules.stylix
        ../modules/shared/stylix.nix
        ../modules/home
      ]
      ++ lib.optional (builtins.pathExists (settings.hostDir + "/extra-home.nix")) (
        settings.hostDir + "/extra-home.nix"
      );
    };
}
