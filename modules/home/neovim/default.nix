# Neovim with a lazy.nvim config (./config), LSPs, formatters and treesitter tooling.
#
# ~/.config/nvim is a link to <configDir>/modules/home/neovim/config, NOT a copy in /nix/store,
# so you can edit the Lua files and restart nvim without rebuilding. lazy.nvim installs
# the plugins on first start and records their versions in config/lazy-lock.json.
{
  config,
  pkgs,
  settings,
  ...
}:
{
  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;
    withNodeJs = true;
    withPython3 = true;
    # Home Manager would write ~/.config/nvim/init.lua (provider paths), but that folder is our
    # link to the repository. Pass the generated Lua through the nvim wrapper instead.
    sideloadInitLua = true;
    extraPackages = with pkgs; [
      tree-sitter
      wl-clipboard
      xclip
    ];
  };

  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${settings.user.configDir}/modules/home/neovim/config";

  # A GUI for the same config.
  home.packages = [ pkgs.neovide ];
}
