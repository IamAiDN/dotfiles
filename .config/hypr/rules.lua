-- Window rules mapped from mango/monitors.conf, plus a couple of useful
-- Hyprland-only fixes that don't conflict with Mango behaviour.

-- Discord opens on tag 1 on HDMI-A-1.
hl.window_rule({
    name  = "discord-hdmi-tag1",
    match = { class = "^discord$" },
    workspace = "HDMI-A-1_1",
})

-- Godot opens on tag 2 on DP-1 (scroller workspace).
hl.window_rule({
    name  = "godot-dp-tag2",
    match = { class = "^([Gg]odot.*|org\\.godotengine\\..*)$" },
    workspace = "DP-1_2",
})

-- Godot playtest debug windows float.
hl.window_rule({
    name  = "godot-debug-float",
    match = { title = ".*\\(DEBUG\\)$" },
    float = true,
})

-- Zed opens on tag 2 on DP-1.
hl.window_rule({
    name  = "zed-dp-tag2",
    match = { class = "^dev\\.zed\\.Zed$" },
    workspace = "DP-1_2",
})

-- Hyprland QoL: ignore maximize requests from clients.
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Hyprland QoL: fix dragging issues with XWayland splash/blank windows.
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})
