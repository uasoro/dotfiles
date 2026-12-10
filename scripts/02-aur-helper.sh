#!/bin/bash

log_step "Updating system and setting up AUR helper"

sudo pacman -Syu --noconfirm
sudo pacman -S --needed --noconfirm base-devel git

detect_aur_helper() {
  if command -v paru >/dev/null 2>&1; then
    echo "paru"
  elif command -v yay >/dev/null 2>&1; then
    echo "yay"
  else
    echo ""
  fi
}

AUR_HELPER="$(detect_aur_helper)"

if [[ -z $AUR_HELPER && $SKIP_AUR != "1" ]]; then
  helper_to_install="${AUR_HELPER_PREF:-yay}"
  echo "No AUR helper found. Installing $helper_to_install..."

  build_dir=$(mktemp -d)
  trap 'rm -rf "$build_dir"' RETURN

  git clone --depth 1 "https://aur.archlinux.org/${helper_to_install}.git" "$build_dir/$helper_to_install"
  (
    cd "$build_dir/$helper_to_install"
    makepkg -si --noconfirm --needed
  )

  AUR_HELPER="$(detect_aur_helper)"
  if [[ -z $AUR_HELPER ]]; then
    echo "Error: Failed to install $helper_to_install." >&2
    exit 1
  fi
fi

export AUR_HELPER
if [[ -n $AUR_HELPER ]]; then
  echo "Using AUR helper: $AUR_HELPER"
fi
