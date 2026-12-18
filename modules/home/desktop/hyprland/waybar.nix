# The top bar. Click and hover actions are in the tooltips. Styling: waybar.css.
{
  pkgs,
  lib,
  settings,
  terminal,
}:
let
  laptop = settings.system.laptop;
  scripts = "$HOME/.config/hypr/scripts";
in
{
  layer = "top";
  position = "top";
  height = 36;
  margin-top = 6;
  margin-left = 8;
  margin-right = 8;
  fixed-center = true;
  spacing = 6;
  modules-left = [
    "custom/launcher"
    "hyprland/workspaces"
    "hyprland/window"
  ];
  modules-center = [ "clock" ];
  modules-right = [
    "cpu"
    "memory"
  ]
  ++ lib.optional (settings.system.gpu == "amd") "custom/gpu"
  ++ [
    "group/system"
    "tray"
    "hyprland/language"
    "network"
    "pulseaudio"
  ]
  ++ lib.optionals laptop [
    "backlight"
    "battery"
  ]
  ++ [ "custom/power" ];

  "custom/launcher" = {
    format = "󰀻";
    tooltip-format = "Applications · Super+D";
    on-click = "pkill -x rofi || rofi -show drun";
  };

  "hyprland/workspaces" = {
    on-scroll-up = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"m+1\" })'";
    on-scroll-down = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"m-1\" })'";
    format = "{name}";
  };

  "hyprland/window" = {
    icon = true;
    icon-size = 16;
    max-length = if laptop then 20 else 28;
    separate-outputs = true;
  };

  "group/system" = {
    orientation = "inherit";
    drawer = {
      transition-duration = 160;
      reveal-delay = 150;
    };
    modules = [
      "custom/system"
      "disk"
      "custom/sunset"
      "custom/github"
    ];
  };

  "custom/system" = {
    format = "󰍛";
    tooltip-format = "Hover for disk, night light and GitHub · Click for btop";
    on-click = "${terminal} -e ${lib.getExe pkgs.btop}";
  };

  "custom/github" = {
    format = "{} ";
    return-type = "json";
    interval = 120;
    exec = "${scripts}/github.sh"; # needs `gh auth login` once
    on-click = "xdg-open https://github.com/notifications";
  };

  cpu = {
    interval = 5;
    format = "CPU {usage}%";
    states = {
      warning = 75;
      critical = 90;
    };
  };

  memory = {
    interval = 5;
    format = "RAM {percentage}%";
    states = {
      warning = 75;
      critical = 90;
    };
    tooltip-format = "{used:0.1f} GiB used / {total:0.1f} GiB";
  };

  "custom/gpu" = {
    exec = "${scripts}/gpu.sh";
    return-type = "json";
    interval = 5;
  };

  disk = {
    interval = 300;
    paths = [ "/" ];
    format = "Disk {percentage_used}%";
    tooltip-format = "{free} free on {path}";
    on-click = lib.getExe pkgs.baobab;
  };

  clock = {
    interval = 60;
    format = "{:%a %d %b  ·  %H:%M}";
    tooltip-format = "<tt>{calendar}</tt>";
    actions = {
      on-scroll-up = "shift_up";
      on-scroll-down = "shift_down";
      on-click-right = "shift_reset";
    };
  };

  "hyprland/language".format = "{shortDescription}";

  "custom/sunset" = {
    exec = "${scripts}/sunset.sh";
    on-click = "${scripts}/sunset-toggle.sh";
    return-type = "json";
    interval = 10;
  };

  tray = {
    icon-size = 16;
    spacing = 8;
  };

  network = {
    interval = 15;
    format-wifi = "{icon}";
    format-icons = [
      "󰤯"
      "󰤟"
      "󰤢"
      "󰤥"
      "󰤨"
    ];
    format-ethernet = "󰈀";
    format-disconnected = "󰤮";
    tooltip-format-wifi = "{essid} · {signalStrength}%\n{ipaddr}\nClick to manage connections";
    tooltip-format-ethernet = "{ifname} · {ipaddr}\nClick to manage connections";
    tooltip-format-disconnected = "Disconnected\nClick to manage connections";
    on-click = "${terminal} -e nmtui";
  };

  pulseaudio = {
    scroll-step = 5;
    format = "{icon} {volume}%{format_source}";
    format-bluetooth = "󰂯 {volume}%{format_source}";
    format-bluetooth-muted = "󰝟 󰂯{format_source}";
    format-muted = "󰝟{format_source}";
    format-source = "  󰍬";
    format-source-muted = "";
    format-icons.default = [
      "󰕿"
      "󰖀"
      "󰕾"
    ];
    tooltip-format = "{desc}\nScroll for volume · Click for mixer\nRight click to mute speakers · Middle click to mute mic";
    on-click = "pavucontrol";
    on-click-right = "pactl set-sink-mute @DEFAULT_SINK@ toggle";
    on-click-middle = "pactl set-source-mute @DEFAULT_SOURCE@ toggle";
  };

  backlight = {
    format = "󰃠 {percent}%";
    tooltip-format = "Brightness · Scroll to adjust";
    on-scroll-up = "brightnessctl set +5%";
    on-scroll-down = "brightnessctl --min-value=1 set 5%-";
  };

  battery = {
    states = {
      warning = 30;
      critical = 15;
    };
    format = "{icon} {capacity}%";
    format-charging = "󰂄 {capacity}%";
    format-plugged = "󰚥 {capacity}%";
    format-icons = [
      "󰁺"
      "󰁼"
      "󰁾"
      "󰂀"
      "󰂂"
      "󰁹"
    ];
  };

  "custom/power" = {
    format = "󰐥";
    tooltip-format = "Lock, suspend, restart or shut down";
    on-click = "${scripts}/powermenu.sh";
  };
}
