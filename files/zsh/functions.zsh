mcd() {
  mkdir -p "${1:?Need to specify an argument}" && cd "$1"
}

portkill() {
  ps="$(lsof -t -i:"$1")"
  if [[ -z "$ps" ]]; then
    echo "no processes found"
  else
    kill -9 "$ps" && echo "$ps"
  fi
}

dwnv() {
  local downloads="$HOME/Downloads"
  [[ $CURRENT_OS == wsl ]] && downloads="/mnt/c/Users/loeiks/Downloads"

  yt-dlp \
    --js-runtimes "bun:$(which bun)" \
    --concurrent-fragments 16 \
    -f "bestvideo[height<=1080]+bestaudio" \
    --merge-output-format mp4 \
    -o "$downloads/%(title)s.%(ext)s" \
    $1
}

# Apply the Nix config, then update Bun globals and pinned tools (pkgs/).
hmswitch() {
  bash "$HOME/dotfiles/scripts/switch.sh" --update
}

portskills() {
  local target="${1:?Usage: portskills <target>}"
  local source=".agents/skills"
  local dest=".$target/skills"

  [[ -d "$source" ]] || {
    echo "Error: $source directory not found"
    return 1
  }

  mkdir -p "$dest" || return 1

  find "$source" -mindepth 1 -maxdepth 1 -print0 |
    while IFS= read -r -d '' item; do
      local name="${item##*/}"
      ln -sfn "$(realpath "$item")" "$dest/$name" || exit 1
    done
}