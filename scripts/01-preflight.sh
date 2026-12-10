#!/bin/bash

log_step "Running preflight checks"

if (( EUID == 0 )); then
  echo "Error: Do not run install.sh as root. Run it as a regular user with sudo privileges." >&2
  exit 1
fi

if [[ ! -f /etc/arch-release ]]; then
  echo "Error: /etc/arch-release not found. This installer targets standard Arch Linux." >&2
  exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
  echo "Error: sudo is required. Install sudo and grant wheel access to your user." >&2
  exit 1
fi

if ! sudo -v; then
  echo "Error: Failed to acquire sudo privileges." >&2
  exit 1
fi

if [[ -e /var/lib/pacman/db.lck ]]; then
  echo "Error: pacman database lock (/var/lib/pacman/db.lck) is present. Wait for other package operations to finish." >&2
  exit 1
fi

# Ensure multilib or standard network access works before package installation
if ! curl -fsSL --max-time 5 https://archlinux.org >/dev/null 2>&1 && ! ping -c 1 -W 3 archlinux.org >/dev/null 2>&1; then
  echo "Warning: Network check to archlinux.org failed; pacman may fail if offline." >&2
fi

echo "Preflight passed for user '$USER' in repo '$REPO_DIR'"
