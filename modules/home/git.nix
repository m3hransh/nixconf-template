# Git with your name and email from settings.toml, the GitHub CLI and lazygit.
{ pkgs, settings, ... }:
{
  programs.git = {
    enable = true;
    settings = {
      user.name = settings.user.fullName;
      user.email = settings.user.email;
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
    };
  };
  programs.delta = {
    enable = true; # readable diffs
    enableGitIntegration = true;
  };
  programs.gh.enable = true; # `gh auth login` once, then clone/PR from the terminal
  programs.lazygit.enable = true;
  home.packages = [ pkgs.git-lfs ];
}
