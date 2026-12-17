{
  lib,
  pkgs,
  ...
}:

let
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  # Vendor CLIs pinned in pkgs/ (see pkgs/default.nix); skip any not built for this platform.
  localPkgs = lib.filter (lib.meta.availableOn pkgs.stdenv.hostPlatform) (
    lib.attrValues (
      import ../pkgs {
        inherit lib;
        inherit (pkgs) callPackage;
      }
    )
  );
in

{
  home.packages = [
    pkgs.zinit
    pkgs.oh-my-posh
    pkgs.neovim
    pkgs.tmux
    pkgs.github-cli
    pkgs.google-cloud-sdk
    pkgs.pnpm
    pkgs.yt-dlp
    pkgs.tree
    pkgs.fzf
    pkgs.ollama
    pkgs.ookla-speedtest
    pkgs.nil
    pkgs.nixfmt
		pkgs.awscli2
  ]
  ++ localPkgs
  ++ lib.optionals (!isDarwin) [
    pkgs.btop
    pkgs.xclip
    pkgs.wsl2-ssh-agent
    pkgs.socat
    pkgs.dnsutils
  ];
}
