# Strata, a local LLM engine. This is its terminal app ("Control"), which upstream
# installs via install.sh; we pin the same archive. nixpkgs has `strata-cli`, but it
# trails upstream's near-daily releases and is Linux only.
#
# Not in the store: `strata launch` downloads the GPU engine (signed) to
# ~/.local/share/strata, and models to the folder you choose.
{ lib, mkBinary }:

mkBinary {
  pname = "strata";
  sources = lib.importJSON ./sources.json;
  # Ships its own Python next to the launcher, and loads libcuda from the host.
  tree = true;
  binaries.strata = "bin/strata";

  # `strata update` would otherwise switch to a copy outside Nix. Upgrade with
  # `bun run update:pkgs`; `strata update --no-control` updates just the engine.
  env.STRATA_NO_HANDOVER = "1";

  meta = {
    description = "Strata, runs large AI models locally";
    homepage = "https://github.com/Niko1221/Strata";
    license = lib.licenses.mit;
  };
}
