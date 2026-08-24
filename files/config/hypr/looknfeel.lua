-- GPD MicroPC first gen: 6" 1280x720 (after rotation) on a Celeron N4120.

hl.config({
  general = {
    gaps_in = 2,
    gaps_out = 4,
    border_size = 1,
  },
  animations = {
    enabled = false,
  },
  -- Rotated Gemini Lake DSI: HW cursors fail page-flips, and hiding the
  -- cursor on every keystroke redraws the whole scene (looks like a jump).
  cursor = {
    no_hardware_cursors = true,
    hide_on_key_press = false,
    hide_on_touch = false,
  },
})
