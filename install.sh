#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$REPO_DIR/config"
DEST_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$DEST_DIR/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

MODE="symlink"
MODULES=()

ALL_MODULES=(
  environment.d
  fastfetch
  fish
  fontconfig
  gtk-3.0
  gtk-4.0
  kitty
  rmpc
  yazi
  zed
)

usage() {
  cat <<EOF
Usage: $(basename "$0") [--symlink | --copy] [module ...]

Install appearance configs into \$XDG_CONFIG_HOME (default: ~/.config).
Existing files are backed up automatically before replacing.

Options:
  --symlink   Link config files/directories into ~/.config (default)
  --copy      Copy config files into ~/.config instead of symlinking
  -h, --help  Show this help message

Available modules:
  ${ALL_MODULES[*]}
EOF
}

for arg in "$@"; do
  case "$arg" in
    --symlink) MODE="symlink" ;;
    --copy)    MODE="copy" ;;
    -h|--help) usage; exit 0 ;;
    *)         MODULES+=("$arg") ;;
  esac
done

if [[ ${#MODULES[@]} -eq 0 ]]; then
  MODULES=("${ALL_MODULES[@]}")
fi

backup_if_exists() {
  local target="$1"
  if [[ -e "$target" || -L "$target" ]]; then
    local rel="${target#"$DEST_DIR"/}"
    mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
    mv "$target" "$BACKUP_DIR/$rel"
    echo "  Backed up $target -> $BACKUP_DIR/$rel"
  fi
}

install_file() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  backup_if_exists "$dst"
  if [[ "$MODE" == "symlink" ]]; then
    ln -s "$src" "$dst"
  else
    cp -a "$src" "$dst"
  fi
}

install_module() {
  local mod="$1"
  local mod_src="$SRC_DIR/$mod"
  local mod_dst="$DEST_DIR/$mod"

  if [[ ! -d "$mod_src" ]]; then
    echo "Unknown module: $mod" >&2
    exit 1
  fi

  echo "Installing $mod ($MODE)..."

  # For shared system config dirs, install per-file so unrelated local files stay intact.
  case "$mod" in
    environment.d|gtk-3.0|gtk-4.0|fish)
      while IFS= read -r -d '' file; do
        local rel="${file#"$mod_src"/}"
        install_file "$file" "$mod_dst/$rel"
      done < <(find "$mod_src" -mindepth 1 \( -type f -o -type l \) -print0)
      ;;
    *)
      backup_if_exists "$mod_dst"
      mkdir -p "$(dirname "$mod_dst")"
      if [[ "$MODE" == "symlink" ]]; then
        ln -s "$mod_src" "$mod_dst"
      else
        cp -a "$mod_src" "$mod_dst"
      fi
      ;;
  esac
}

mkdir -p "$DEST_DIR"

for mod in "${MODULES[@]}"; do
  install_module "$mod"
done

echo ""
echo "Done!"
if [[ -d "$BACKUP_DIR" ]]; then
  echo "Previous configs were backed up to: $BACKUP_DIR"
fi
