# Watch, record and edit video. The system side (codecs, OBS virtual camera) is modules/nixos/media.nix.
{
  pkgs,
  lib,
  settings,
  ...
}:
lib.mkIf settings.hasDesktop (
  lib.mkMerge [
    {
      programs.mpv.enable = true;
      xdg.configFile."mpv/mpv.conf".source = ./mpv.conf;
      home.packages = with pkgs; [
        ffmpeg-full # convert/cut anything: `ffmpeg -i in.mkv out.mp4`
        yt-dlp
        imv # image viewer
      ];
    }
    (lib.mkIf settings.features.videoEditing {
      home.packages = with pkgs; [
        kdePackages.kdenlive # video editor
        audacity # audio editor
      ];
      # OBS itself is installed system-wide (modules/nixos/media.nix); these are its plugins' home.
      programs.obs-studio = {
        enable = true;
        plugins = with pkgs.obs-studio-plugins; [
          obs-backgroundremoval # virtual green screen
          obs-pipewire-audio-capture # record one app's sound
          input-overlay # show keys pressed, for tutorials
        ];
      };
    })
  ]
)
