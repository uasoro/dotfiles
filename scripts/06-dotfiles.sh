#!/bin/bash

log_step "Deploying dotfiles and user environment"

backup_ts=$(date +%Y%m%d-%H%M%S)

backup_if_needed() {
  local target="$1"
  local expected_link="${2:-}"

  if [[ -L $target ]]; then
    local current
    current=$(readlink -f "$target" 2>/dev/null || true)
    if [[ -n $expected_link && $current == "$(readlink -f "$expected_link" 2>/dev/null)" ]]; then
      return 1
    fi
    mv "$target" "${target}.bak.${backup_ts}"
    echo "Backed up symlink $target -> ${target}.bak.${backup_ts}"
  elif [[ -e $target ]]; then
    mv "$target" "${target}.bak.${backup_ts}"
    echo "Backed up $target -> ${target}.bak.${backup_ts}"
  fi
  return 0
}

deploy_link() {
  local src="$1"
  local dest="$2"
  mkdir -p "$(dirname "$dest")"

  if [[ $CONFIG_MODE == "copy" ]]; then
    if [[ -L $dest ]]; then
      rm -f "$dest"
    elif [[ -e $dest ]]; then
      mv "$dest" "${dest}.bak.${backup_ts}"
      echo "Backed up $dest -> ${dest}.bak.${backup_ts}"
    fi
    cp -Rf "$src" "$dest"
  else
    if backup_if_needed "$dest" "$src"; then
      ln -sfn "$src" "$dest"
    fi
  fi
}

deploy_copy_if_missing() {
  local src="$1"
  local dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ ! -e $dest ]]; then
    cp -Rf "$src" "$dest"
  fi
}

# 1. Link repository to ~/.local/share/omarchy (if cloned elsewhere)
mkdir -p "$(dirname "$OMARCHY_TARGET_DIR")"
repo_real=$(realpath "$REPO_DIR")
target_real=$(realpath "$OMARCHY_TARGET_DIR" 2>/dev/null || true)
if [[ $repo_real != "$target_real" ]]; then
  backup_if_needed "$OMARCHY_TARGET_DIR" "$repo_real" || true
  ln -sfn "$repo_real" "$OMARCHY_TARGET_DIR"
fi
export OMARCHY_PATH="$OMARCHY_TARGET_DIR"
export PATH="$OMARCHY_PATH/bin:$PATH"

# 2. Persist OMARCHY_PATH for login shells, uwsm, and desktop sessions
printf 'export OMARCHY_PATH="%s"\n' "$OMARCHY_PATH" | sudo tee /etc/omarchy.conf >/dev/null
sudo chmod 0644 /etc/omarchy.conf

mkdir -p "$HOME/.config/uwsm/env.d"
cp -f "$OMARCHY_PATH/default/uwsm/env.d/10-omarchy" "$HOME/.config/uwsm/env.d/10-omarchy"
cp -f "$OMARCHY_PATH/default/uwsm/default" "$HOME/.config/uwsm/default"

# 3. Install custom icon font and fontconfig
mkdir -p "$HOME/.local/share/fonts"
cp -f "$OMARCHY_PATH/default/fonts/omarchy/omarchy.ttf" "$HOME/.local/share/fonts/omarchy.ttf"
mkdir -p "$HOME/.config/fontconfig/conf.d"
ln -sfn "$OMARCHY_PATH/default/fontconfig/conf.avail/50-omarchy.conf" "$HOME/.config/fontconfig/conf.d/50-omarchy.conf"
fc-cache -f >/dev/null 2>&1 || true

# 4. Deploy ~/.config entries
symlink_configs=(
  alacritty
  btop
  fastfetch
  foot
  ghostty
  git
  hypr
  kitty
  lazygit
  opencode
  tmux
  wireplumber
  xdg-desktop-portal
  hyprland-mimeapps.list
  starship.toml
)

for item in "${symlink_configs[@]}"; do
  if [[ -e $OMARCHY_PATH/config/$item ]]; then
    deploy_link "$OMARCHY_PATH/config/$item" "$HOME/.config/$item"
  fi
done

# Mutable user-writable configs are copied if missing so GUI/runtime changes don't dirty git
deploy_copy_if_missing "$OMARCHY_PATH/config/omarchy" "$HOME/.config/omarchy"
deploy_copy_if_missing "$OMARCHY_PATH/config/qtengine/config.json" "$HOME/.config/qtengine/config.json"
deploy_copy_if_missing "$OMARCHY_PATH/default/xdg-terminal-exec/hyprland-xdg-terminals.list" "$HOME/.config/xdg-terminals.list"

# Also place fastfetch config at /etc/fastfetch/config.jsonc without Omarchy OS rebranding
if [[ -f $OMARCHY_PATH/etc/fastfetch/config.jsonc ]]; then
  sudo mkdir -p /etc/fastfetch
  sudo install -m 0644 "$OMARCHY_PATH/etc/fastfetch/config.jsonc" /etc/fastfetch/config.jsonc
fi

# 5. Configure ~/.bashrc idempotently
bashrc="$HOME/.bashrc"
if [[ ! -f $bashrc ]]; then
  cp -f "$OMARCHY_PATH/default/bashrc" "$bashrc"
elif ! grep -qF 'default/bash/env-bootstrap' "$bashrc"; then
  cp -a "$bashrc" "${bashrc}.bak.${backup_ts}"
  echo "Backed up $bashrc -> ${bashrc}.bak.${backup_ts}"
  cat >>"$bashrc" <<'EOF'

# Omarchy shell environment & aliases
if [[ -r "$HOME/.local/share/omarchy/default/bash/env-bootstrap" ]]; then
  source "$HOME/.local/share/omarchy/default/bash/env-bootstrap"
fi
if [[ $- == *i* ]] && [[ -r "$OMARCHY_PATH/default/bash/rc" ]]; then
  source "$OMARCHY_PATH/default/bash/rc"
fi
EOF
fi

# 6. Install desktop launchers & icons
mkdir -p "$HOME/.local/share/applications" "$HOME/.local/share/icons/hicolor"
cp -rf "$OMARCHY_PATH/applications/icons/"* "$HOME/.local/share/icons/hicolor/" 2>/dev/null || true
"$OMARCHY_PATH/bin/omarchy-refresh-applications"

# 7. Standard XDG user directories and default apps
mkdir -p "$HOME/Work" "$HOME/Pictures/Screenshots"
xdg-user-dirs-update
XDG_CURRENT_DESKTOP= xdg-mime default firefox.desktop \
  x-scheme-handler/http x-scheme-handler/https text/html >/dev/null 2>&1 || true
XDG_CURRENT_DESKTOP= xdg-mime default org.gnome.Nautilus.desktop inode/directory >/dev/null 2>&1 || true

# 8. AI Agent skills & instructions
"$OMARCHY_PATH/bin/omarchy-agent-skills-link" || true
"$OMARCHY_PATH/bin/omarchy-agent-pi-defaults" || true
"$OMARCHY_PATH/bin/omarchy-agent-instructions" >/dev/null 2>&1 || true

# 9. Seed default theme headlessly if none is active yet
if [[ ! -s $HOME/.local/state/omarchy/current/theme.name ]]; then
  OMARCHY_THEME_HEADLESS=1 "$OMARCHY_PATH/bin/omarchy-theme-set" tokyo-night || true
fi
mkdir -p "$HOME/.config/btop/themes"
ln -snf "$HOME/.local/state/omarchy/current/theme/btop.theme" "$HOME/.config/btop/themes/current.theme"

echo "Dotfiles deployed successfully."
