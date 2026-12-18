# Language toolchains and their language servers, picked by settings.features.languages.
# Nix tooling is always installed because you edit this repository with it.
{
  pkgs,
  lib,
  settings,
  ...
}:
let
  langs = settings.features.languages;
  byLanguage = with pkgs; {
    python = [
      python3
      uv # fast pip/venv replacement: `uv init`, `uv add requests`
      ruff
      pyright
    ];
    node = [
      nodejs
      pnpm
      typescript
      typescript-language-server
      prettier
      vscode-langservers-extracted # html, css, json, eslint
    ];
    go = [
      go
      gopls
      delve
    ];
    rust = [
      rustc
      cargo
      rustfmt
      clippy
      rust-analyzer
    ];
  };
  unknown = lib.subtractLists (builtins.attrNames byLanguage) langs;
in
{
  assertions = [
    {
      assertion = unknown == [ ];
      message = "settings.toml: unknown features.languages ${toString unknown}; choose from ${toString (builtins.attrNames byLanguage)}.";
    }
  ];

  home.packages =
    (with pkgs; [
      gcc # tree-sitter and many build scripts need a C compiler
      gnumake
      nil
      nixd
      nixfmt
      bash-language-server
      shellcheck
      lua-language-server
      stylua
      marksman
      lazydocker
    ])
    ++ lib.concatMap (l: byLanguage.${l} or [ ]) langs;
}
