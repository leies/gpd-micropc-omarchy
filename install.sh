#!/usr/bin/env bash
# Install GPD MicroPC (first gen) tweaks on Omarchy Linux.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")" && pwd)
STAMP=$(date +%Y%m%d%H%M%S)
BACKUP_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/gpd-micropc-omarchy/backup-$STAMP"

need_root() {
  if (( EUID == 0 )); then
    "$@"
  elif command -v sudo >/dev/null 2>&1; then
    sudo "$@"
  else
    echo "Need root for: $*" >&2
    echo "Install sudo or re-run as root." >&2
    exit 1
  fi
}

backup() {
  local src=$1
  [[ -e $src ]] || return 0
  local dest="$BACKUP_DIR$src"
  mkdir -p "$(dirname "$dest")"
  cp -a "$src" "$dest"
}

copy_user() {
  local rel=$1 dest=$2 mode=${3:-0644}
  mkdir -p "$(dirname "$dest")"
  backup "$dest"
  install -m "$mode" "$ROOT/files/$rel" "$dest"
}

copy_root() {
  local rel=$1 dest=$2 mode=${3:-0644}
  need_root mkdir -p "$(dirname "$dest")"
  if [[ -e $dest ]]; then
    backup "$dest"
  fi
  need_root install -m "$mode" "$ROOT/files/$rel" "$dest"
}

echo "==> GPD MicroPC Omarchy installer"
echo "    backups: $BACKUP_DIR"

if [[ -r /sys/class/dmi/id/product_name ]]; then
  product=$(< /sys/class/dmi/id/product_name)
  vendor=$(< /sys/class/dmi/id/sys_vendor)
  echo "    DMI: $vendor $product"
  if [[ $vendor != GPD || $product != MicroPC ]]; then
    echo "    warning: this does not look like a first-gen GPD MicroPC" >&2
  fi
fi

echo "==> packages"
PKGS=(modemmanager usb_modeswitch terminus-font usbutils jq socat)
if command -v omarchy >/dev/null 2>&1 && omarchy pkg add --help >/dev/null 2>&1; then
  omarchy pkg add "${PKGS[@]}" || need_root pacman -S --noconfirm --needed "${PKGS[@]}"
else
  need_root pacman -S --noconfirm --needed "${PKGS[@]}"
fi

echo "==> user Hyprland / Omarchy / UWSM config"
copy_user config/hypr/monitors.lua "$HOME/.config/hypr/monitors.lua"
copy_user config/hypr/input.lua "$HOME/.config/hypr/input.lua"
copy_user config/hypr/looknfeel.lua "$HOME/.config/hypr/looknfeel.lua"
copy_user config/hypr/hyprland.lua "$HOME/.config/hypr/hyprland.lua"
copy_user config/hypr/autostart.lua "$HOME/.config/hypr/autostart.lua"
copy_user config/omarchy/gpd-micropc-display.sh "$HOME/.config/omarchy/gpd-micropc-display.sh" 0755
copy_user config/uwsm/env-hyprland "$HOME/.config/uwsm/env-hyprland"

echo "==> system files"
copy_root etc/sddm/hyprland-gpd-micropc.lua /etc/sddm/hyprland-gpd-micropc.lua
copy_root etc/sddm.conf.d/20-gpd-micropc.conf /etc/sddm.conf.d/20-gpd-micropc.conf
copy_root etc/limine-entry-tool.d/gpd-micropc.conf /etc/limine-entry-tool.d/gpd-micropc.conf
copy_root etc/mkinitcpio.conf.d/gpd-micropc.conf /etc/mkinitcpio.conf.d/gpd-micropc.conf
copy_root etc/udev/rules.d/60-gpd-micropc.rules /etc/udev/rules.d/60-gpd-micropc.rules

echo "==> console font"
if [[ -f /etc/vconsole.conf ]]; then
  backup /etc/vconsole.conf
  if grep -q '^FONT=' /etc/vconsole.conf; then
    need_root sed -i 's/^FONT=.*/FONT=ter-v32n/' /etc/vconsole.conf
  else
    printf '\nFONT=ter-v32n\n' | need_root tee -a /etc/vconsole.conf >/dev/null
  fi
fi

echo "==> udev + serial group + modem"
need_root udevadm control --reload
need_root udevadm trigger --subsystem-match=tty --subsystem-match=usb || true
need_root usermod -aG uucp "$USER" || true
need_root systemctl enable --now ModemManager.service || true

echo "==> rebuild UKI / initramfs"
if command -v limine-mkinitcpio >/dev/null 2>&1; then
  need_root limine-mkinitcpio
elif command -v mkinitcpio >/dev/null 2>&1; then
  need_root mkinitcpio -P
else
  echo "    warning: no limine-mkinitcpio/mkinitcpio; reboot may not pick up kernel cmdline" >&2
fi

if command -v hyprctl >/dev/null 2>&1; then
  hyprctl reload >/dev/null 2>&1 || true
fi

echo
echo "Done. Backups are in $BACKUP_DIR"
echo "Reboot so kernel cmdline, SDDM greeter rotation, and UWSM env take effect."
echo "After reboot: hold the physical middle button and move the pad to scroll."
echo "WWAN (if a SIM is present) shows up as a GSM device in NetworkManager."
echo "RS-232 is /dev/ttyS1 (symlink /dev/ttyGPD-RS232); log out/in for the uucp group."
