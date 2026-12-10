#!/bin/bash

log_step "Enabling systemd services and configuring greetd + tuigreet"

system_services=(
  NetworkManager.service
  bluetooth.service
  power-profiles-daemon.service
  greetd.service
)

for svc in "${system_services[@]}"; do
  if systemctl list-unit-files "$svc" --no-legend 2>/dev/null | grep -q .; then
    sudo systemctl enable "$svc"
  fi
done

# Do not block boot waiting for network connectivity
sudo systemctl mask NetworkManager-wait-online.service >/dev/null 2>&1 || true

# Enable PipeWire & WirePlumber globally for all user sessions
sudo systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service

# Configure greetd with tuigreet launching Hyprland via uwsm
greetd_conf="/etc/greetd/config.toml"
desired_greetd=$(cat <<'EOF'
[terminal]
vt = 1

[default_session]
command = "tuigreet --time --remember --remember-session --cmd 'uwsm start -e -D Hyprland hyprland.desktop'"
user = "greeter"
EOF
)

sudo mkdir -p /etc/greetd
if [[ -f $greetd_conf ]] && [[ $(<"$greetd_conf") != "$desired_greetd" ]]; then
  backup_ts=$(date +%Y%m%d-%H%M%S)
  sudo cp -a "$greetd_conf" "${greetd_conf}.bak.${backup_ts}"
  echo "Backed up existing $greetd_conf to ${greetd_conf}.bak.${backup_ts}"
fi

printf '%s\n' "$desired_greetd" | sudo tee "$greetd_conf" >/dev/null
sudo chmod 0644 "$greetd_conf"
