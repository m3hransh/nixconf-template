#!/usr/bin/env bash
# Everything that must pass before a change is done. Agents run this; so does CI.
# It evaluates every host but builds and switches nothing, so it is safe to run anywhere.
set -euo pipefail
cd "$(dirname "$0")/.."
export NIX_CONFIG="${NIX_CONFIG:-experimental-features = nix-command flakes}"

fail=0
step() { printf '\n\e[1m==> %s\e[0m\n' "$*"; }

untracked=$(git ls-files --others --exclude-standard -- '*.nix' '*.toml' '*.lua' 'hosts/' 'modules/' || true)
if [[ -n $untracked ]]; then
  printf '\e[33m! Flakes ignore files git does not know. Run `git add` on:\e[0m\n%s\n' "$untracked"
  fail=1
fi

step "Formatting, lint and every NixOS host (nix flake check)"
nix flake check --keep-going || fail=1

step "Home Manager-only hosts"
for host in $(nix eval --json .#homeConfigurations --apply builtins.attrNames | tr -d '[]"' | tr ',' ' '); do
  printf '  %s ... ' "$host"
  if nix eval --raw ".#homeConfigurations.$host.activationPackage.drvPath" >/dev/null; then
    echo ok
  else
    fail=1
  fi
done

step "Shell scripts (shellcheck)"
nix run nixpkgs#shellcheck -- -S warning setup.sh scripts/*.sh || fail=1

if ((fail)); then
  printf '\n\e[31mSome checks failed.\e[0m Formatting problems: run `nix fmt`.\n'
  exit 1
fi
printf '\n\e[32mAll checks passed.\e[0m\n'
