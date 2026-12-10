#!/bin/bash
set -euo pipefail

# Idempotent modular installer for Omarchy-based Hyprland/Quickshell dotfiles
# on top of a clean Arch Linux (minimal profile) installation.

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
export REPO_DIR="$SCRIPT_DIR"
export OMARCHY_TARGET_DIR="${OMARCHY_TARGET_DIR:-$HOME/.local/share/omarchy}"
export AUR_HELPER_PREF="${AUR_HELPER_PREF:-}"
export SKIP_AUR="${SKIP_AUR:-0}"
export CONFIG_MODE="${CONFIG_MODE:-symlink}" # symlink | copy

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --aur-helper <yay|paru>  Preferred AUR helper to install if neither exists (default: yay)
  --skip-aur               Skip installing AUR packages
  --copy                   Copy config files instead of symlinking them
  --symlink                Symlink static config files (default)
  -h, --help               Show this help message
EOF
}

while (( $# > 0 )); do
  case "$1" in
    --aur-helper)
      [[ -n ${2:-} ]] || { echo "Error: --aur-helper requires yay or paru" >&2; exit 1; }
      case "$2" in
        yay | paru) AUR_HELPER_PREF="$2" ;;
        *) echo "Error: unsupported AUR helper '$2' (expected yay or paru)" >&2; exit 1 ;;
      esac
      shift 2
      ;;
    --skip-aur)
      SKIP_AUR=1
      shift
      ;;
    --copy)
      CONFIG_MODE="copy"
      shift
      ;;
    --symlink)
      CONFIG_MODE="symlink"
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

log_step() {
  printf '\n\033[1;34m==> %s\033[0m\n' "$1"
}

export -f log_step

source "$REPO_DIR/scripts/01-preflight.sh"
source "$REPO_DIR/scripts/02-aur-helper.sh"
source "$REPO_DIR/scripts/03-drivers.sh"
source "$REPO_DIR/scripts/04-packages.sh"
source "$REPO_DIR/scripts/05-services.sh"
source "$REPO_DIR/scripts/06-dotfiles.sh"

printf '\n\033[1;32m✓ Installation complete!\033[0m\n'
printf 'Reboot your machine (sudo reboot) to start greetd + Hyprland.\n'
