# Every setting and its default. hosts/<name>/settings.toml only has to name what differs.
# Documented in docs/settings.md. When you add a setting, add it here AND in that doc.
{
  user = {
    username = "";
    fullName = "";
    email = "";
    # Where this repository is cloned. Empty means ~/nixconf.
    configDir = "";
    # Only for kind = "home": your home folder on the other distribution.
    homeDirectory = "";
  };

  system = {
    kind = "nixos"; # "nixos" | "home"
    arch = "x86_64-linux";
    hostname = "nixos";
    timezone = "UTC";
    locale = "en_US.UTF-8";
    keyboardLayout = "us";
    keyboardVariant = "";
    # Never change this after the first install. See docs/settings.md.
    stateVersion = "26.05";
    boot = "uefi"; # "uefi" | "bios"
    grubDevice = ""; # bios only, for example "/dev/sda"
    gpu = "none"; # "amd" | "nvidia" | "intel" | "none"
    laptop = false;
    nvidia = {
      open = true; # open kernel module; set false for GPUs older than RTX 20xx / GTX 16xx
      prime = false; # laptops with an integrated + an NVIDIA GPU
      intelBusId = "";
      amdgpuBusId = "";
      nvidiaBusId = "";
    };
  };

  desktop = {
    environment = "hyprland"; # "hyprland" | "gnome" | "none"
    browser = "firefox"; # "firefox" | "brave" | "google-chrome" | "chromium"
    # A base16 scheme name from https://github.com/tinted-theming/schemes
    theme = "tokyo-night-dark";
    # Relative to the repository root.
    wallpaper = "assets/wallpaper.png";
    font = "Intel One Mono";
    fontPackage = "intel-one-mono";
    monoFont = "JetBrainsMono Nerd Font";
    monoFontPackage = "nerd-fonts.jetbrains-mono";
  };

  features = {
    ai = true; # Claude Code
    aiExtras = [ ]; # more agent CLIs, from: "codex" "opencode" "github-copilot-cli" "aider-chat"
    localLLM = false; # Ollama, GPU accelerated when it can be
    videoEditing = true; # Kdenlive, OBS Studio, Audacity
    docker = true;
    vscode = false;
    # Toolchains + language servers: "python" "node" "go" "rust"
    languages = [
      "python"
      "node"
    ];
  };

  packages = {
    system = [ ];
    home = [ ];
  };
}
