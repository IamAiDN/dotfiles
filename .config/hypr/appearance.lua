hl.config({
    general = {
        gaps_in  = 2,
        gaps_out = { top = 1, right = 5, bottom = 5, left = 5 },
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
        rounding         = 8,
        rounding_power = 2,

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
hl.curve("rislandOut", { type = "bezier", points = { {0.34, 1}, {0.64, 1} } })
hl.animation({ leaf = "border",           enabled = true, speed = 3.4, bezier = "rislandOut" })
hl.animation({ leaf = "windows",          enabled = true, speed = 3.4, bezier = "rislandOut", style = "slide left" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 3.4, bezier = "rislandOut", style = "slide right" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.4, bezier = "rislandOut", style = "slidevert" })
hl.animation({ leaf = "layersIn",         enabled = true, speed = 3.4, bezier = "rislandOut" })
hl.animation({ leaf = "layersOut",        enabled = true, speed = 3.4, bezier = "rislandOut" })

---------------------
---- LAYER RULES ----
---------------------
hl.layer_rule({
    name  = "fuzzel-popin",
    match = { namespace = "^(launcher|fuzzel)$" },
    animation = "popin 95%",
})
