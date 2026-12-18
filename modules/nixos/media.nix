# Codecs: GStreamer plugins so GTK/GNOME apps play H.264, H.265, AAC, MP3...
# (ffmpeg-full, mpv, OBS and Kdenlive bring their own, see modules/home/media.nix.)
{
  pkgs,
  lib,
  settings,
  ...
}:
lib.mkIf settings.hasDesktop {
  environment.systemPackages = with pkgs.gst_all_1; [
    gstreamer
    gst-plugins-base
    gst-plugins-good
    gst-plugins-bad
    gst-plugins-ugly
    gst-libav
    pkgs.libva-utils # `vainfo` shows which codecs your GPU decodes
  ];

  # OBS with its virtual camera (needs a kernel module, so it is set up system-wide).
  programs.obs-studio = lib.mkIf settings.features.videoEditing {
    enable = true;
    enableVirtualCamera = true;
  };

  services.gvfs.enable = true; # phones, USB drives and trash in file managers
  services.udisks2.enable = true;
  services.printing.enable = true;
}
