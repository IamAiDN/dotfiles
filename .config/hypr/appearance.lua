-- Appearance, animations and layout settings mapped from mango/appearance.conf.

hl.config({
    general = {
        gaps_in  = 4,
        gaps_out = { top = 5, right = 10, bottom = 5, left = 10 },
        border_size = 2,

        col = {
            active_border   = "rgba(9d7cd8ff)", -- focus_color
            inactive_border = "rgba(3d3752ff)", -- border_color
            nogroup_border         = "rgba(8f9fe8ff)", -- scratchpad_color
            nogroup_border_active  = "rgba(9d7cd8ff)", -- global_color
        },

        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",

        snap = {
            enabled = false, -- Mango: enable_floating_snap=0
        },
    },

    decoration = {
        rounding       = 0,     -- Mango: border_radius=0
        rounding_power = 2,

        active_opacity   = 1.0,  -- Mango: focused_opacity=1.0
        inactive_opacity = 0.92, -- Mango: unfocused_opacity=0.92

        shadow = {
            enabled      = false, -- Mango: shadows=0, layer_shadows=0
            range        = 12,
            render_power = 3,
            color        = "rgba(000000ff)",
        },

        glow = {
            enabled = false,
        },

        blur = {
            enabled          = true,
            size             = 4,    -- Mango: blur_params_radius=4
            passes           = 2,    -- Mango: blur_params_num_passes=2
            noise            = 0.01, -- Mango: blur_params_noise=0.01
            brightness       = 0.9,  -- Mango: blur_params_brightness=0.9
            contrast         = 0.9,  -- Mango: blur_params_contrast=0.9
            vibrancy         = 0.2,  -- Mango: saturation 1.2
            new_optimizations = false, -- Mango: blur_optimized=0
        },

        -- Closest equivalent to Mango's dim_enable / dim_unfocused_color
        dim_inactive = true,
        dim_strength = 0.2,
    },

    animations = {
        enabled = true, -- Mango: animations=1, layer_animations=1
        workspace_wraparound = false,
    },

    dwindle = {
        preserve_split = false, -- Mango: dwindle_preserve_split=0
        smart_split    = false, -- Mango: dwindle_smart_split=0
    },

    master = {
        new_status = "master", -- Mango: new_is_master=1
        mfact      = 0.55,     -- Mango: default_master_factor=0.55
    },

    scrolling = {
        -- Mango scroller: full-width columns (proportion 1.0), no wrap.
        fullscreen_on_one_column = false,
        column_width   = 1.0,
        explicit_column_widths = "0.5, 0.85, 1.0", -- scroller_proportion_preset
        wrap_focus     = false,
        wrap_swapcol   = false,
    },

    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = true,
        background_color        = "rgba(131120ff)", -- root_color
        focus_on_activate       = true,             -- focus_on_activate=1
        enable_swallow          = false,
    },

    cursor = {
        no_hardware_cursors = true,
        persistent_warps    = true,
        warp_on_change_workspace = true, -- Mango: warp_cursor=1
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

-- Mango animation curves:
--   open/move/tag/fade-in = 0.16, 1.0, 0.3, 1.0
--   close/fade-out        = 0.25, 1.0, 0.5, 1.0
hl.curve("mangoOpen",  { type = "bezier", points = { {0.16, 1.0}, {0.3, 1.0} } })
hl.curve("mangoClose", { type = "bezier", points = { {0.25, 1.0}, {0.5, 1.0} } })
hl.curve("linear",     { type = "bezier", points = { {0, 0},      {1, 1}     } })

-- Mango durations: move 280ms, open 180ms, tag 200ms, close 140ms, focus 0ms.
-- Hyprland speeds are inverse-ish; values chosen to feel close to those durations.
hl.animation({ leaf = "global",        enabled = true,  speed = 10, bezier = "default" })

-- Mango: animation_duration_focus=0 (no focus animation)
hl.animation({ leaf = "border",        enabled = false, speed = 5,  bezier = "mangoOpen" })

-- Window movement (280ms)
hl.animation({ leaf = "windows",       enabled = true,  speed = 4,  bezier = "mangoOpen" })

-- Open: slide + fade-in, 180ms
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 6,  bezier = "mangoOpen",  style = "slide" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 7,  bezier = "mangoClose", style = "slide" })

hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 6,  bezier = "mangoOpen" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 7,  bezier = "mangoClose" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 5,  bezier = "mangoOpen" })

-- Layers: open zoom (85%), close fade, 180ms/140ms
hl.animation({ leaf = "layers",        enabled = true,  speed = 5,  bezier = "mangoOpen" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 6,  bezier = "mangoOpen",  style = "popin 85%" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 7,  bezier = "mangoClose", style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 6,  bezier = "mangoOpen" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 7,  bezier = "mangoClose" })

-- Tag switch: horizontal slide, 200ms
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 5,  bezier = "mangoOpen",  style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 5,  bezier = "mangoOpen",  style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 5,  bezier = "mangoClose", style = "slide" })

hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,  bezier = "mangoOpen" })

-----------------
---- LAYER RULES ----
-----------------

-- Mango layer rules: launcher opens with zoom / closes with fade;
-- notifications open with slide / close with fade.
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
