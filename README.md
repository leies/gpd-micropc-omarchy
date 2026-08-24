# gpd-micropc-omarchy

Working Omarchy Linux tweaks for the **first-gen GPD MicroPC** (not MicroPC 2).

Tested on:

- DMI: `GPD MicroPC`, BIOS 4.18
- Intel Celeron N4120, UHD Graphics 600 (`i915`)
- Native panel `DSI-1` 720×1280 @ 60 Hz (used in landscape)
- SINO WEALTH USB keyboard/pointer (`0603:1008`)
- Intel Wireless-AC 7265, RTL8111 Ethernet, Quectel EC200A WWAN (`2c7c:6005`)

## What this sets up

| Area | Tweak |
| --- | --- |
| Display | Hyprland `transform 3` (270°) on `DSI-1` only; scale `1.25` |
| Boot / greeter | `fbcon=rotate:3`; SDDM greeter uses the same transform |
| Flicker | `i915.enable_psr=0 enable_dc=0 enable_fbc=0 enable_ips=0`; software cursors; `AQ_NO_MODIFIERS=1` |
| Pointer | Natural scroll; **hold middle button + move pad to scroll**; tap middle = middle click |
| Keyboard at LUKS | `MODULES+=(battery)` in initramfs |
| Console | Terminus `ter-v32n` |
| WWAN | ModemManager + USB autosuspend off for the Quectel |
| Serial | `/dev/ttyGPD-RS232` → `ttyS1`, user in `uucp` |

This is **not** for GPD MicroPC 2 (ALPS touchpad, different DMI).

## Install

On Omarchy (Arch):

```bash
git clone https://github.com/leies/gpd-micropc-omarchy.git
cd gpd-micropc-omarchy
chmod +x install.sh
./install.sh
```

The script needs `sudo` for `/etc` files, packages, and UKI rebuild. It backs up replaced files under `~/.local/state/gpd-micropc-omarchy/`.

**Reboot** after install.

## After reboot

- Built-in screen should be landscape, bar on top.
- Hold the **physical middle button** and move the trackpad to scroll.
- External HDMI / USB-C DP stay unrotated.
- Cellular: NetworkManager GSM device (`cdc-wdm0`) if a SIM is present.
- Serial: `/dev/ttyS1` or `/dev/ttyGPD-RS232` (new login after install).

Scale is `1.25` in `~/.config/hypr/monitors.lua`. Change `omarchy_monitor_scale` or use Omarchy Display settings.

## Files

```
files/config/hypr/          user Hyprland (monitors, input, looknfeel, autostart)
files/config/omarchy/       DSI transform watchdog
files/config/uwsm/          Hyprland env (linear GBM buffers)
files/etc/sddm/             greeter compositor config
files/etc/sddm.conf.d/      point SDDM at that config
files/etc/limine-entry-tool.d/  kernel cmdline
files/etc/mkinitcpio.conf.d/    battery module
files/etc/udev/rules.d/     RS-232 symlink + modem autosuspend
```

`install.sh` copies these into `~/.config/` and `/etc/`.

## Notes

- Do **not** set `fbcon=rotate:1` on this BIOS; it is 180° off Hyprland transform 3.
- Do **not** set `AQ_NO_ATOMIC=1`; on this panel it modesets the CRTC several times at login.
- Omarchy’s clamshell helper can rewrite `DSI-1` without transform. `gpd-micropc-display.sh` restores transform 3 only if it was dropped.
- Kernel DRM already reports panel orientation **Right Side Up**, which matches transform 3.

## License

MIT
