-- Discord opens on tag 1 on HDMI-A-1 (workspace 11).
hl.window_rule({
    name      = "discord-hdmi-tag1",
    match     = { class = "^discord$" },
    workspace = "11",
})

-- Godot opens on tag 2 on DP-1 (workspace 2).
hl.window_rule({
    name      = "godot-dp-tag2",
    match     = { class = "^([Gg]odot.*|org\\.godotengine\\..*)$" },
    workspace = "2",
})

-- Godot playtest debug windows float.
hl.window_rule({
    name  = "godot-debug-float",
    match = { title = ".*\\(DEBUG\\)$" },
    float = true,
})

-- Hyprland QoL: ignore maximize requests from clients.
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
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
