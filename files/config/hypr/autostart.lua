-- Restore DSI-1 transform only if something else dropped it (no timed modesets).
o.exec_on_start((os.getenv("HOME") or "") .. "/.config/omarchy/gpd-micropc-display.sh")
