# Desktop applications and which program opens which file type.
{
  pkgs,
  lib,
  settings,
  ...
}:
let
  browser =
    {
      firefox = {
        pkg = pkgs.firefox;
        desktop = "firefox.desktop";
      };
      brave = {
        pkg = pkgs.brave;
        desktop = "brave-browser.desktop";
      };
      google-chrome = {
        pkg = pkgs.google-chrome;
        desktop = "google-chrome.desktop";
      };
      chromium = {
        pkg = pkgs.chromium;
        desktop = "chromium-browser.desktop";
      };
    }
    .${settings.desktop.browser};

  video = [
    "video/mp4"
    "video/matroska"
    "video/x-matroska"
    "video/webm"
    "video/quicktime"
    "video/x-msvideo"
    "audio/mpeg"
    "audio/flac"
    "audio/ogg"
    "audio/x-wav"
  ];
  images = [
    "image/png"
    "image/jpeg"
    "image/webp"
    "image/gif"
  ];
in
lib.mkIf settings.hasDesktop {
  home.packages = [
    browser.pkg
    pkgs.zathura # PDF reader with vim keys
  ];
  home.sessionVariables.BROWSER = lib.getExe browser.pkg;

  programs.vscode = lib.mkIf settings.features.vscode {
    enable = true;
    package = pkgs.vscode.fhs; # extensions with their own binaries work as on other distributions
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "x-scheme-handler/http" = browser.desktop;
      "x-scheme-handler/https" = browser.desktop;
      "text/html" = browser.desktop;
      "application/pdf" = "org.pwmt.zathura.desktop";
    }
    // lib.genAttrs video (_: "mpv.desktop")
    // lib.genAttrs images (_: "imv.desktop");
  };
  xdg.configFile."mimeapps.list".force = true;
}
