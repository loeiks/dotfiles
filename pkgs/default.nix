# Local packages: every directory in pkgs/ is one package, named after the
# directory (which must match its pname, so flake.nix can allow it as unfree).
#
# Adding a tool = create pkgs/<pname>/{default.nix,update.js}, then run
# `bun run update:pkgs <pname>` to generate its sources.json.
{ lib, callPackage }:

let
  mkBinary = callPackage ./mk-binary.nix { };
  dirs = lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./.);
in
lib.mapAttrs (name: _: callPackage ./${name} { inherit mkBinary; }) dirs
