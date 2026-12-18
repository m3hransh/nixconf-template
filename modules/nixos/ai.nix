# Local LLMs with Ollama, using the GPU when there is one.
# The agent CLIs (Claude Code and friends) are per user: modules/home/ai.nix.
{
  pkgs,
  lib,
  settings,
  ...
}:
let
  ollamaFor = {
    amd = pkgs.ollama-rocm;
    nvidia = pkgs.ollama-cuda;
    intel = pkgs.ollama-vulkan;
    none = pkgs.ollama;
  };
in
lib.mkIf (settings.system.kind == "nixos" && settings.features.localLLM) {
  services.ollama = {
    enable = true;
    package = ollamaFor.${settings.system.gpu};
    # Only this machine can reach it. Open the firewall yourself to share it.
    host = "127.0.0.1";
  };
}
