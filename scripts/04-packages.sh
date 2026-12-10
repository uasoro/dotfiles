#!/bin/bash

log_step "Installing official and AUR packages"

read_pkg_list() {
  local file="$1"
  [[ -f $file ]] || return 0
  sed -e 's/[[:space:]]*#.*//' -e '/^[[:space:]]*$/d' "$file"
}

mapfile -t official_pkgs < <(read_pkg_list "$REPO_DIR/install/packages-official.txt")
if (( ${#official_pkgs[@]} > 0 )); then
  echo "Installing ${#official_pkgs[@]} official packages..."
  sudo pacman -S --needed --noconfirm "${official_pkgs[@]}"
fi

if [[ $SKIP_AUR != "1" && -n ${AUR_HELPER:-} ]]; then
  mapfile -t aur_pkgs < <(read_pkg_list "$REPO_DIR/install/packages-aur.txt")
  if (( ${#aur_pkgs[@]} > 0 )); then
    echo "Installing AUR packages: ${aur_pkgs[*]}"
    for pkg in "${aur_pkgs[@]}"; do
      if ! "$AUR_HELPER" -S --needed --noconfirm "$pkg"; then
        echo "Warning: Optional AUR package '$pkg' failed to install; continuing." >&2
      fi
    done
  fi
fi
