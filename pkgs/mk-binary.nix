# Builder for vendor CLIs that upstream ships only as prebuilt binaries
# (usually behind a `curl ... | sh` installer).
#
# Instead of running the installer, we pin the per-platform artifacts it would
# download in a `sources.json` next to the package, so every machine gets the
# exact same version. `bun run update` regenerates those JSON files.
#
#   mkBinary {
#     pname = "foo";
#     sources = lib.importJSON ./sources.json;  # { version; systems.<system> = { url; hash; }; }
#     archive = true;                          # false if the artifact *is* the binary
#     tree = false;                            # true if the binaries need the rest of the archive
#     binaries.foo = "path/in/archive/foo";    # $out/bin name -> file in the artifact
#     env.FOO_DISABLE_AUTO_UPDATE = "1";       # baked into a wrapper
#     meta = { ... };
#   }
#
# With `tree = true` the whole archive goes to $out/lib/<pname> and $out/bin gets
# symlinks into it. Its files are left unpatched, so they use the host's loader:
# needed for apps that dlopen host GPU drivers (libcuda), but won't run on NixOS.
{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  unzip,
  autoPatchelfHook,
}:

{
  pname,
  sources,
  archive ? true,
  tree ? false,
  binaries ? { ${pname} = pname; },
  env ? { },
  meta ? { },
}:

let
  inherit (sources) version;
  system = stdenv.hostPlatform.system;
  source = sources.systems.${system} or (throw "${pname}: unsupported system ${system}");
  extension = lib.findFirst (ext: lib.hasSuffix ext source.url) "" [ ".tar.gz" ".tgz" ".tar.xz" ".zip" ];
in
stdenv.mkDerivation {
  inherit pname version;

  src = fetchurl {
    inherit (source) url hash;
    # URLs may end in query strings; keep the extension so unpacking works.
    name = "${pname}-${version}${lib.optionalString archive extension}";
  };

  # Archives unpack into the build dir; a raw artifact is copied in as
  # `./<pname>`, so installPhase looks the same either way.
  sourceRoot = ".";
  unpackCmd = lib.optionalString (!archive) ''cp "$curSrc" ${lib.escapeShellArg pname}'';

  nativeBuildInputs =
    [ unzip ]
    ++ lib.optional (env != { }) makeWrapper
    # Point dynamically linked binaries at Nix's glibc so they also run on
    # NixOS (static binaries are left untouched).
    ++ lib.optional (stdenv.hostPlatform.isLinux && !tree) autoPatchelfHook;

  dontConfigure = true;
  dontBuild = true;
  # Stripping can break vendor signatures and embedded payloads.
  dontStrip = true;
  dontPatchELF = tree;

  installPhase = ''
    runHook preInstall
    ${lib.optionalString tree ''
      mkdir -p "$out/bin" "$out/lib/${pname}"
      cp -a . "$out/lib/${pname}/"
      rm -f "$out/lib/${pname}/env-vars" # written by stdenv, not upstream
    ''}
    ${lib.concatStrings (
      lib.mapAttrsToList (
        name: file:
        if tree then
          ''
            test -x "$out/lib/${pname}/"${lib.escapeShellArg file}
            ln -s "$out/lib/${pname}/"${lib.escapeShellArg file} "$out/bin/"${lib.escapeShellArg name}
          ''
        else
          ''
            install -Dm755 ${lib.escapeShellArg file} "$out/bin/"${lib.escapeShellArg name}
          ''
      ) binaries
    )}
    runHook postInstall
  '';

  postFixup = lib.concatStrings (
    lib.mapAttrsToList (name: _: ''
      wrapProgram "$out/bin/"${lib.escapeShellArg name} ${
        lib.concatStringsSep " " (lib.mapAttrsToList (k: v: "--set ${k} ${lib.escapeShellArg v}") env)
      }
    '') (lib.optionalAttrs (env != { }) binaries)
  );

  meta = {
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = lib.attrNames sources.systems;
    mainProgram = lib.head (lib.attrNames binaries);
  } // meta;
}
