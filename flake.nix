{
  description = "A NixOS starter for developers: Hyprland, Neovim, Claude Code, video tools. Configure it in one TOML file per machine.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      my = import ./lib { inherit inputs lib; };

      # Every folder in hosts/ that has a settings.toml is a machine.
      # `kind = "nixos"` hosts become nixosConfigurations, `kind = "home"` hosts
      # become homeConfigurations (Home Manager only, for Ubuntu, Fedora, WSL...).
      hosts = my.discoverHosts ./hosts;
      nixosHosts = lib.filterAttrs (_: h: h.kind == "nixos") hosts;
      homeHosts = lib.filterAttrs (_: h: h.kind == "home") hosts;

      forAllSystems = lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      nixosConfigurations = lib.mapAttrs (_: my.mkNixos) nixosHosts;
      homeConfigurations = lib.mapAttrs (_: my.mkHome) homeHosts;

      # `nix fmt` formats every .nix file.
      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);

      # `nix develop` gives you the tools to work on this repository.
      devShells = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              nixfmt-tree
              nixfmt
              statix
              deadnix
              nil
              nixd
              nvd
              nh
            ];
          };
        }
      );

      # `nix flake check` runs these, and so does CI.
      checks = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          format = pkgs.runCommand "check-format" { nativeBuildInputs = [ pkgs.nixfmt-tree ]; } ''
            cp -r ${./.} src && chmod -R u+w src && cd src
            treefmt --ci --no-cache
            touch $out
          '';
          lint = pkgs.runCommand "check-lint" { nativeBuildInputs = [ pkgs.statix ]; } ''
            cd ${./.} && statix check -c statix.toml .
            touch $out
          '';
        }
      );
    };
}
