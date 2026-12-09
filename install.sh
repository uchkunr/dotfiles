#!/usr/bin/env bash
# Symlink dotfiles into $HOME on macOS and Linux.
# Anything already in the way is moved to <name>.bak-<timestamp>.
set -euo pipefail

DOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d%H%M%S)"

link() {
  local src="$DOT/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    echo "ok      $dst"
    return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "$dst.bak-$STAMP"
    echo "backup  $dst.bak-$STAMP"
  fi
  ln -s "$src" "$dst"
  echo "linked  $dst"
}

case "$(uname -s)" in
  Darwin) ln -sfn macos.toml "$DOT/config/alacritty/platform.toml" ;;
  *) rm -f "$DOT/config/alacritty/platform.toml" ;;
esac

link shell/bashrc               "$HOME/.bashrc"
link shell/zshrc                "$HOME/.zshrc"
link config/starship.toml       "$CFG/starship.toml"
link config/alacritty           "$CFG/alacritty"
link config/nvim                "$CFG/nvim"
link config/ccstatusline        "$CFG/ccstatusline"
