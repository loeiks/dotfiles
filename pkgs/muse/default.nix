# Muse Code. Upstream installs via `curl https://dev.meta.ai/install.sh | sh`,
# which writes a self-updating binary outside Nix; we pin the release artifact.
{ lib, mkBinary }:

mkBinary {
  pname = "muse";
  sources = lib.importJSON ./sources.json;
  # The artifact is a single static executable, not an archive.
  archive = false;

  meta = {
    description = "Muse Code, Meta's terminal coding agent";
    homepage = "https://dev.meta.ai";
    license = lib.licenses.unfree;
  };
}
