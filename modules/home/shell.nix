# Fish shell, Starship prompt and the command-line tools every developer reaches for.
{
  pkgs,
  settings,
  ...
}:
let
  dir = settings.user.configDir;
  rebuild =
    if settings.system.kind == "nixos" then
      "nh os switch ${dir} -H ${settings.host}"
    else
      "nh home switch ${dir} -c ${settings.host} -b backup";
in
{
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set fish_greeting # no welcome message

      # `y`: open yazi, and cd into the folder you were in when you quit it
      function y
        set tmp (mktemp -t "yazi-cwd.XXXXXX")
        yazi $argv --cwd-file="$tmp"
        if read -z cwd < "$tmp"; and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
          builtin cd -- "$cwd"
        end
        rm -f -- "$tmp"
      end
    '';
    shellAliases = {
      # Apply the configuration in ${dir}
      inherit rebuild;
      # Update every input (nixpkgs, Home Manager...) to its newest version, then apply
      upgrade = "nix flake update --flake ${dir} && ${rebuild}";
      # Open this configuration in your editor
      nixconf = "cd ${dir} && nvim .";
      ls = "eza --icons --group-directories-first";
      ll = "eza -l --icons --git --group-directories-first";
      lg = "lazygit";
    };
    plugins = [
      {
        name = "grc";
        src = pkgs.fishPlugins.grc.src;
      }
      {
        name = "fzf-fish";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
      {
        name = "done"; # desktop notification when a long command finishes
        src = pkgs.fishPlugins.done.src;
      }
    ];
  };
  # Bash stays available (scripts, tutorials) and gets the same prompt.
  programs.bash.enable = true;

  programs.starship.enable = true;
  programs.zoxide.enable = true; # `z proj` jumps to ~/code/project
  programs.fzf.enable = true;
  programs.eza.enable = true;
  programs.bat.enable = true;
  programs.btop.enable = true;
  programs.yazi.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true; # `use flake` in .envrc loads a project's dev shell on cd
  };

  home.packages = with pkgs; [
    nh
    ripgrep
    fd
    jq
    yq-go
    grc
    tldr
    fastfetch
    httpie
    ouch # extract/compress any archive
    trash-cli
    just
  ];
}
