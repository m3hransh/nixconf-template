# Boot, Nix itself, users, network, locale and fonts.
{
  pkgs,
  lib,
  settings,
  getPackage,
  ...
}:
let
  inherit (settings) user system;
in
{
  # Boot loader
  boot.loader = lib.mkMerge [
    (lib.mkIf (system.boot == "uefi") {
      systemd-boot.enable = true;
      systemd-boot.configurationLimit = 10; # older generations stay in the boot menu
      systemd-boot.editor = false;
      efi.canTouchEfiVariables = true;
    })
    (lib.mkIf (system.boot == "bios") {
      grub.enable = true;
      grub.device = system.grubDevice;
    })
  ];
  boot.supportedFilesystems = [ "ntfs" ];

  # Nix
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
    trusted-users = [
      "root"
      user.username
    ];
    auto-optimise-store = true;
  };
  nixpkgs.config.allowUnfree = true;

  # nh: `nh os switch` shows a diff of what changes and cleans old generations.
  programs.nh = {
    enable = true;
    flake = user.configDir;
    clean.enable = true;
    clean.extraArgs = "--keep-since 14d --keep 5";
  };

  # Lets downloaded binaries (Mason LSPs, pip wheels, VS Code extensions) run on NixOS.
  programs.nix-ld.enable = true;

  # User
  users.users.${user.username} = {
    isNormalUser = true;
    description = user.fullName;
    extraGroups = [
      "wheel" # sudo
      "networkmanager"
      "video"
      "audio"
    ];
    shell = pkgs.fish;
  };
  programs.fish.enable = true;

  # Network
  networking.hostName = system.hostname;
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  # Locale and keyboard
  time.timeZone = system.timezone;
  i18n.defaultLocale = system.locale;
  services.xserver.xkb = {
    layout = system.keyboardLayout;
    variant = system.keyboardVariant;
  };
  console.useXkbConfig = true;

  # Programs every machine needs
  programs.git.enable = true;
  programs.gnupg.agent.enable = true;
  environment.systemPackages =
    (with pkgs; [
      vim
      curl
      wget
      unzip
      pciutils
      usbutils
      file
    ])
    ++ map (getPackage pkgs) settings.packages.system;

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts.iosevka
    nerd-fonts.caskaydia-cove
    (getPackage pkgs settings.desktop.fontPackage)
  ];

  services.fstrim.enable = true;
  zramSwap.enable = true;

  system.stateVersion = system.stateVersion;
}
