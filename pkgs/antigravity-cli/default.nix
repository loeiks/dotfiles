# Antigravity CLI. Upstream installs via a shell bootstrapper; we pin the same
# per-platform tarballs it downloads.
{ lib, mkBinary }:

mkBinary {
  pname = "antigravity-cli";
  sources = lib.importJSON ./sources.json;
  binaries.agy = "antigravity";

  # The CLI self-updates by replacing its own binary, which can't work in the
  # read-only Nix store. Upgrade with `bun run update:pkgs` instead.
  env.AGY_CLI_DISABLE_AUTO_UPDATE = "1";

  meta = {
    description = "Antigravity CLI, Google's terminal coding agent";
    homepage = "https://antigravity.google";
    license = lib.licenses.unfree;
  };
}
