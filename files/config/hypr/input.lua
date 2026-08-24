-- GPD MicroPC first gen: SINO WEALTH USB pointer + physical scroll wheel.
-- See https://wiki.hypr.land/Configuring/Basics/Variables/#input

hl.config({
  input = {
    sensitivity = 0.3,
    accel_profile = "adaptive",
    natural_scroll = true,

    -- Hold the physical middle button and move the pointer to scroll.
    -- 274 is BTN_MIDDLE. A tap without movement still middle-clicks.
    scroll_method = "on_button_down",
    scroll_button = 274,
    scroll_button_lock = false,

    touchpad = {
      natural_scroll = true,
    },
  },
})

-- Same HID mouse as `hyprctl devices`; the product string is UTF-16 misread.
hl.device({
  name = "sino-wealth-唰匀䈀\u{2000}䬀攀礀戀漀愀爀搀-mouse",
  natural_scroll = true,
  scroll_method = "on_button_down",
  scroll_button = 274,
  scroll_button_lock = false,
})
