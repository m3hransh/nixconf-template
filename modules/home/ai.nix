# AI coding agents. Claude Code is on by default; add others in features.aiExtras.
{
  pkgs,
  lib,
  settings,
  getPackage,
  ...
}:
let
  f = settings.features;
  allowedExtras = [
    "codex" # OpenAI
    "opencode" # any provider, open source
    "github-copilot-cli"
    "aider-chat"
  ];
  unknown = lib.subtractLists allowedExtras f.aiExtras;
in
{
  assertions = [
    {
      assertion = unknown == [ ];
      message = "settings.toml: unknown features.aiExtras ${toString unknown}; choose from ${toString allowedExtras}.";
    }
  ];

  # The `ollama` command for features.localLLM comes with the system service (modules/nixos/ai.nix).
  home.packages = lib.optional f.ai pkgs.claude-code ++ map (getPackage pkgs) f.aiExtras;
}
