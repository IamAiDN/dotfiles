hl.config({
    general = {
        gaps_in  = 4,
        gaps_out = { top = 5, right = 3, bottom = 3, left = 3 },
        border_size = 1,

        col = {
            active_border   = "rgba(9d7cd8ff)",
            inactive_border = "rgba(3d3752ff)",
            nogroup_border         = "rgba(8f9fe8ff)",
            nogroup_border_active  = "rgba(9d7cd8ff)",
        },

        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",

        snap = {
            enabled = false,
        },
    },

    decoration = {
        rounding       = 4,
        rounding_power = 1,

        active_opacity   = 1.0,
        inactive_opacity = 0.92,

        shadow = {
            enabled      = false,
            range        = 12,
            render_power = 3,
            color        = "rgba(000000ff)",
        },

        glow = {
            enabled = false,
        },

        blur = {
            enabled          = true,
            size             = 4,
            passes           = 2,
            noise            = 0.01,
            brightness       = 0.9,
            contrast         = 0.9,
            vibrancy         = 0.2,
            new_optimizations = false,
        },

        dim_inactive = true,
        dim_strength = 0.2,
    },

    animations = {
        enabled = true,
        workspace_wraparound = false,
    },

    dwindle = {
        preserve_split = false,
        smart_split    = false,
    },

    master = {
        new_status = "master",
        mfact      = 0.55,
    },

    scrolling = {
        fullscreen_on_one_column = false,
        column_width   = 1.0,
        explicit_column_widths = "0.5, 0.85, 1.0",
        wrap_focus     = false,
        wrap_swapcol   = false,
    },

    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = true,
        background_color        = "rgba(131120ff)",
        focus_on_activate       = true,
        enable_swallow          = false,
    },

    cursor = {
        no_hardware_cursors = true,
        persistent_warps    = true,
        warp_on_change_workspace = true,
        warp_on_toggle_special   = true,
        warp_on_monitor_change   = true,
    },

    binds = {
        -- Mango: focus_cross_monitor=0
        window_direction_monitor_fallback = false,
        workspace_back_and_forth = false,
        allow_workspace_cycles   = false,
    },
})

----------------------
---- ANIMATIONS ----
----------------------
hl.curve("smoothOut", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } })
hl.animation({ leaf = "border",     enabled = true, speed = 5.39, bezier = "smoothOut" })
hl.animation({ leaf = "windows",    enabled = true, speed = 4.5,  bezier = "smoothOut", style = "slide" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.0,  bezier = "smoothOut", style = "slide right" })

---------------------
---- LAYER RULES ----
---------------------
hl.layer_rule({
    name  = "mango-launcher-animation",
    match = { namespace = "^(launcher|fuzzel)$" },
    animation = "popin 85%",
})

hl.layer_rule({
    name  = "mango-notifications-animation",
    match = { namespace = "^(notifications|dunst)$" },
    animation = "slide",
})
