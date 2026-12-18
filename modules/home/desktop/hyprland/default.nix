# Hyprland for your user: key bindings (hyprland.lua), Waybar, Rofi, Mako, lock and idle.
{
  pkgs,
  lib,
  settings,
  ...
}:
let
  laptop = settings.system.laptop;
  terminal = "ghostty";
  # The setting's values (firefox, brave...) are also the nixpkgs package names.
  browser = lib.getExe pkgs.${settings.desktop.browser};
  luaString = s: ''"${lib.escape [ "\"" "\\" ] s}"'';
  luaBool = b: if b then "true" else "false";
in
lib.mkIf (settings.hasDesktop && settings.desktop.environment == "hyprland") {
  home.packages = with pkgs; [
    grimblast # screenshots
    hyprpicker # colour picker
    hyprsunset # night light
    pamixer
    pavucontrol
    brightnessctl
    playerctl
    libnotify
    wl-clipboard
    cliphist
    rofimoji
    nwg-displays # arrange monitors with the mouse, it writes ~/.config/hypr/monitors.lua
    networkmanagerapplet
    nautilus # file manager
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    xwayland.enable = true;
    systemd.enable = false; # UWSM starts the session
    # The values from settings.toml come first, then hyprland.lua uses them.
    extraConfig = ''
      local settings = {
        terminal = ${luaString terminal},
        browser = ${luaString browser},
        kbLayout = ${luaString settings.system.keyboardLayout},
        kbVariant = ${luaString settings.system.keyboardVariant},
        vscode = ${luaBool settings.features.vscode},
      }
      ${builtins.readFile ./hyprland.lua}
    '';
  };

  programs.hyprlock.enable = true;
  services.hyprpaper.enable = true;
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
      };
      listener = [
        {
          timeout = 300;
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 600;
          on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
        }
      ]
      ++ lib.optional laptop {
        timeout = 900;
        on-timeout = "systemctl suspend";
      };
    };
  };

  programs.waybar = {
    enable = true;
    systemd.enable = true;
    style = builtins.readFile ./waybar.css;
    settings = [
      (import ./waybar.nix {
        inherit
          pkgs
          lib
          settings
          terminal
          ;
      })
    ];
  };

  programs.rofi = {
    enable = true;
    theme = ./rofi.rasi;
    settings = {
      inherit terminal;
      show-icons = true;
      icon-theme = "Papirus-Dark";
      display-drun = "";
      drun-display-format = "{name}";
      hover-select = true;
      me-select-entry = "";
      me-accept-entry = "MousePrimary";
    };
  };

  services.mako = {
    enable = true;
    settings = {
      font = "CaskaydiaCove Nerd Font 11";
      width = 300;
      height = 100;
      margin = "10";
      padding = "15";
      border-size = 2;
      border-radius = 10;
      max-icon-size = 48;
      default-timeout = 5000;
      max-visible = 5;
      layer = "overlay";
      anchor = "top-right";
      sort = "-time";
      on-button-right = "dismiss-all";
      background-color = "#1e1e2e";
      text-color = "#d9e0ee";
      border-color = "#313244";
      progress-color = "over #89b4fa";
      "urgency=high" = {
        border-color = "#f38ba8";
        default-timeout = 0;
      };
    };
  };

  services.cliphist.enable = true; # clipboard history: Super+V

  xdg.configFile."hypr/scripts" = {
    source = ./scripts;
    recursive = true;
  };
  xdg.configFile."mako/icons".source = ./icons;
}
