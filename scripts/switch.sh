#!/usr/bin/env bash
set -euo pipefail

# Apply the repo's Home Manager flake. Uses `nix run` so the home-manager CLI
# never has to be installed (installing it collides with the flake's
# programs.home-manager.enable).
#
#   scripts/switch.sh            # switch only (used by prep.sh)
#   scripts/switch.sh --update   # switch, then `bun run update`; switches again
#                                # if a pinned tool in pkgs/ got a new version

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO"

case "$(uname -s)" in
  Darwin) profile="loeiks-m" ;;
  *)      profile="loeiks" ;;
esac

switch() { nix run home-manager -- switch --flake "$REPO#$profile"; }
pins() { cat pkgs/*/sources.json | cksum; }

switch
[[ "${1:-}" == "--update" ]] || exit 0

before="$(pins)"
bun run update
if [[ "$(pins)" != "$before" ]]; then
  echo "==> Pinned packages changed, switching again to install them"
  switch
fi
