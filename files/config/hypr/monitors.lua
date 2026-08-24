-- GPD MicroPC first gen (Omarchy / Hyprland)
-- Native panel is 720x1280 DSI portrait; laptop use is landscape at 270°.

local omarchy_gdk_scale = 1
local omarchy_monitor_scale = 1.25

hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))

-- Keep transform on DSI-1 only so HDMI / USB-C displays are not rotated.
-- Do not use the empty-output matcher here — it can also hit DSI-1.
hl.monitor({ output = "DSI-1", mode = "preferred", position = "0x0", scale = omarchy_monitor_scale, transform = 3 })
hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "DP-1", mode = "preferred", position = "auto", scale = 1 })
