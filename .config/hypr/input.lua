-- Input settings mapped from mango/input.conf.

hl.config({
    input = {
        kb_layout  = "gb", -- Mango: xkb_rules_layout=gb
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        repeat_rate          = 25,    -- Mango: repeat_rate=25
        repeat_delay         = 600,   -- Mango: repeat_delay=600
        numlock_by_default   = false, -- Mango: numlock_on=0

        -- Mango: sloppy_focus=1 -> loose follow_mouse
        follow_mouse = 2,

        sensitivity   = 0.0,      -- Mango: mouse_accel_speed=0.0
        accel_profile = "adaptive", -- Mango: mouse_accel_profile=1
        natural_scroll = false,    -- Mango: mouse_natural_scrolling=0
        left_handed    = false,    -- Mango: trackpad_left_handed=0

        touchpad = {
            tap_to_click           = true,  -- tap_to_click=1
            tap_and_drag           = true,  -- tap_and_drag=1
            drag_lock              = true,  -- drag_lock=1
            natural_scroll         = false, -- trackpad_natural_scrolling=0
            disable_while_typing   = true,  -- trackpad_disable_while_typing=1
            middle_button_emulation = false, -- trackpad_middle_button_emulation=0
        },
    },
})

-- Mango gesturebind entries are touchpad swipe gestures. Hyprland's gesture
-- API does not expose per-direction focus or an overview, so those gestures
-- are intentionally not mapped here; keyboard/mouse tag navigation covers them.
