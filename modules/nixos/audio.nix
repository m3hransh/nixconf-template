# PipeWire for sound (also serves PulseAudio and JACK apps), plus Bluetooth.
{
  pkgs,
  lib,
  settings,
  ...
}:
lib.mkIf settings.hasDesktop {
  security.rtkit.enable = true;
  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # JACK apps (Ardour, Bitwig...): start them with `pw-jack <app>`.
  environment.systemPackages = [ pkgs.pipewire.jack ];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings.General.Experimental = true; # shows headset battery level
  };
}
