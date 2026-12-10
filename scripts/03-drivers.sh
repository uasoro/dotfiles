#!/bin/bash

log_step "Detecting hardware / VM environment and installing graphics drivers"

driver_pkgs=(mesa vulkan-icd-loader)

is_vm=0
if systemd-detect-virt --vm --quiet; then
  is_vm=1
  virt_type=$(systemd-detect-virt --vm 2>/dev/null || echo "vm")
  echo "Virtual machine detected ($virt_type): using Mesa/llvmpipe-compatible stack."
else
  # CPU microcode on bare metal
  if grep -qi "GenuineIntel" /proc/cpuinfo 2>/dev/null; then
    driver_pkgs+=(intel-ucode)
  elif grep -qi "AuthenticAMD" /proc/cpuinfo 2>/dev/null; then
    driver_pkgs+=(amd-ucode)
  fi
fi

has_intel_gpu=0
has_amd_gpu=0
has_nvidia_gpu=0

shopt -s nullglob
for dev in /sys/bus/pci/devices/*; do
  [[ -r $dev/vendor && -r $dev/class ]] || continue
  vendor=$(<"$dev/vendor")
  class=$(<"$dev/class")
  [[ ${class,,} == 0x03* ]] || continue
  case "${vendor,,}" in
    0x8086) has_intel_gpu=1 ;;
    0x1002) has_amd_gpu=1 ;;
    0x10de) has_nvidia_gpu=1 ;;
  esac
done
shopt -u nullglob

if (( has_intel_gpu )); then
  driver_pkgs+=(vulkan-intel intel-media-driver)
fi

if (( has_amd_gpu )); then
  driver_pkgs+=(vulkan-radeon)
fi

if (( has_nvidia_gpu && ! is_vm )); then
  driver_pkgs+=(linux-headers nvidia-open-dkms nvidia-utils libva-nvidia-driver)
fi

echo "Installing graphics/driver packages: ${driver_pkgs[*]}"
sudo pacman -S --needed --noconfirm "${driver_pkgs[@]}"
