-- Keybinds mapped from mango/keybinds.conf, plus hardware/media keys.
-- Mango per-monitor tags are emulated via tags.lua.

local tags = require("tags")

local mainMod = "SUPER"

-----------------
---- HELPERS ----
-----------------

-- Mango minimize/restore emulated with a special workspace (SUPER+I / SUPER+SHIFT+I).
local MINIMIZED_TAG = "minimized"
local MINIMIZED_WS = "special:minimized"

local function minimize_window()
    local win = hl.get_active_window()
    if not win then
        return
    end
    hl.dispatch(hl.dsp.window.tag({ tag = "+" .. MINIMIZED_TAG, window = win }))
    hl.dispatch(hl.dsp.window.move({ window = win, workspace = MINIMIZED_WS, follow = false }))
end

local function restore_minimized()
    local target = hl.get_active_workspace()
    if not target or target.special then
        target = hl.get_workspace(tags.ws_name((hl.get_active_monitor() and hl.get_active_monitor().name) or tags.outputs[1], 1))
    end
    if not target then
        return
    end
    local wins = hl.get_windows({ tag = MINIMIZED_TAG }) or {}
    for _, win in ipairs(wins) do
        hl.dispatch(hl.dsp.window.move({ window = win, workspace = target.addressable_name, follow = false }))
        hl.dispatch(hl.dsp.window.tag({ tag = "-" .. MINIMIZED_TAG, window = win }))
    end
end

-- Mango gaps binds: ALT+SHIFT+X increment, ALT+SHIFT+Z decrement, ALT+SHIFT+R toggle.
local gap_delta = 0
local gaps_hidden = false

local function refresh_gaps()
    if gaps_hidden then
        hl.config({ general = { gaps_in = 0, gaps_out = 0 } })
        return
    end
    local inner = math.max(0, 4 + gap_delta)
    local outer_v = math.max(0, 5 + gap_delta)
    local outer_h = math.max(0, 10 + gap_delta)
    hl.config({
        general = {
            gaps_in = inner,
            gaps_out = { top = outer_v, right = outer_h, bottom = outer_v, left = outer_h },
        },
    })
end

local function inc_gaps(step)
    gap_delta = math.max(-10, math.min(30, gap_delta + step))
    refresh_gaps()
end

local function toggle_gaps()
    gaps_hidden = not gaps_hidden
    refresh_gaps()
end

--------------------------------------------
---- RELOAD / LAUNCH / WINDOW CONTROL ----
--------------------------------------------

-- reload config
hl.bind(mainMod .. " + R", hl.dsp.reload_config(), { description = "Reload Hyprland config" })

-- menu and terminal
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd("fuzzel"), { description = "App launcher" })
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("kitty"), { description = "Terminal" })

-- exit / kill client
hl.bind(mainMod .. " + Q", hl.dsp.window.close(), { description = "Close window" })

-- app binds
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd("firefox"), { description = "Firefox" })
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("thunar"), { description = "File manager" })

-- switch window focus
hl.bind(mainMod .. " + Tab", hl.dsp.window.cycle_next(), { description = "Focus next window in stack" })
hl.bind("ALT + Left",  hl.dsp.focus({ direction = "left" }),  { description = "Focus left" })
hl.bind("ALT + Right", hl.dsp.focus({ direction = "right" }), { description = "Focus right" })
hl.bind("ALT + Up",    hl.dsp.focus({ direction = "up" }),    { description = "Focus up" })
hl.bind("ALT + Down",  hl.dsp.focus({ direction = "down" }),  { description = "Focus down" })

-- move window within the tiling
hl.bind(mainMod .. " + SHIFT + Up",    hl.dsp.window.swap({ direction = "up" }),    { description = "Move window up" })
hl.bind(mainMod .. " + SHIFT + Down",  hl.dsp.window.swap({ direction = "down" }),  { description = "Move window down" })
hl.bind(mainMod .. " + SHIFT + Left",  hl.dsp.window.swap({ direction = "left" }),  { description = "Move window left" })
hl.bind(mainMod .. " + SHIFT + Right", hl.dsp.window.swap({ direction = "right" }), { description = "Move window right" })

-- switch window status
hl.bind("ALT + Tab",       hl.dsp.focus({ last = true }), { description = "Jump to last focused window" })
hl.bind("ALT + backslash", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
hl.bind("ALT + A",         hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }), { description = "Toggle maximize screen" })
hl.bind("ALT + F",         hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }), { description = "Toggle fullscreen" })
-- Hyprland has no separate fake-fullscreen mode; maximized is the closest.
hl.bind("ALT + SHIFT + F", hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }), { description = "Toggle fake fullscreen (maximized)" })
hl.bind(mainMod .. " + I",         minimize_window, { description = "Minimize window" })
hl.bind(mainMod .. " + SHIFT + I", restore_minimized, { description = "Restore minimized windows" })
-- Mango SUPER+O (toggleoverlay) has no Hyprland equivalent (no overview/overlay).

------------------------------------
---- SCROLLER / LAYOUT BINDS ----
------------------------------------

-- Scroller layout column proportion controls.
hl.bind("ALT + E", hl.dsp.layout("colresize 1.0"), { description = "Scroller: proportion 1.0" })
hl.bind("ALT + X", hl.dsp.layout("colresize +conf"), { description = "Scroller: next proportion preset" })

-- Scroller stack left/right. Mango's up/down stack variants have no direct
-- Hyprland scrolling-layout message.
hl.bind("ALT + " .. mainMod .. " + CTRL + Left",  hl.dsp.layout("swapcol l"), { description = "Scroller: stack left" })
hl.bind("ALT + " .. mainMod .. " + CTRL + Right", hl.dsp.layout("swapcol r"), { description = "Scroller: stack right" })

-- Dwindle manual split direction (Mango: alt+shift Return)
hl.bind("ALT + SHIFT + Return", hl.dsp.layout("togglesplit"), { description = "Toggle dwindle split direction" })

-- switch layout
hl.bind(mainMod .. " + N", tags.cycle_layout, { description = "Cycle tag layout" })

------------------------------------
---- TAGS / WORKSPACES ----
------------------------------------

-- tag switch (left/right, current monitor, no wrap)
hl.bind(mainMod .. " + Left",  function() tags.focus_step(-1) end, { description = "Previous tag" })
hl.bind(mainMod .. " + Right", function() tags.focus_step(1) end,  { description = "Next tag" })

-- switch to nearest occupied tag in direction
hl.bind("CTRL + Left",  function() tags.focus_occupied(-1) end, { description = "Previous occupied tag" })
hl.bind("CTRL + Right", function() tags.focus_occupied(1) end,  { description = "Next occupied tag" })

-- swap current tag with neighbour
hl.bind("CTRL + " .. mainMod .. " + Left",  function() tags.swap_tag(-1) end, { description = "Swap tag left" })
hl.bind("CTRL + " .. mainMod .. " + Right", function() tags.swap_tag(1) end,  { description = "Swap tag right" })

-- tags 1-9: focus on current monitor, and move active window there
for i = 1, tags.tag_count do
    hl.bind(mainMod .. " + " .. i, function() tags.focus_tag(i) end, { description = "Focus tag " .. i })
    hl.bind(mainMod .. " + SHIFT + " .. i, function() tags.move_to_tag(i) end, { description = "Move window to tag " .. i })
end

-- monitor switch
hl.bind("ALT + SHIFT + Left",  function() tags.focus_monitor("left") end,  { description = "Focus monitor left" })
hl.bind("ALT + SHIFT + Right", function() tags.focus_monitor("right") end, { description = "Focus monitor right" })
hl.bind(mainMod .. " + ALT + Left",  function() tags.move_tag_to_monitor("left") end,  { description = "Move tag to monitor left" })
hl.bind(mainMod .. " + ALT + Right", function() tags.move_tag_to_monitor("right") end, { description = "Move tag to monitor right" })

-- gaps
hl.bind("ALT + SHIFT + X", function() inc_gaps(1) end,  { description = "Increase gaps" })
hl.bind("ALT + SHIFT + Z", function() inc_gaps(-1) end, { description = "Decrease gaps" })
hl.bind("ALT + SHIFT + R", toggle_gaps,                 { description = "Toggle gaps" })

-- move floating window (50px steps)
hl.bind("CTRL + SHIFT + Up",    hl.dsp.window.move({ x = 0,  y = -50, relative = true }), { description = "Move window up" })
hl.bind("CTRL + SHIFT + Down",  hl.dsp.window.move({ x = 0,  y = 50,  relative = true }), { description = "Move window down" })
hl.bind("CTRL + SHIFT + Left",  hl.dsp.window.move({ x = -50, y = 0,  relative = true }), { description = "Move window left" })
hl.bind("CTRL + SHIFT + Right", hl.dsp.window.move({ x = 50,  y = 0,  relative = true }), { description = "Move window right" })

-- resize window (50px steps)
hl.bind("CTRL + ALT + Up",    hl.dsp.window.resize({ x = 0,  y = -50, relative = true }), { description = "Resize window up" })
hl.bind("CTRL + ALT + Down",  hl.dsp.window.resize({ x = 0,  y = 50,  relative = true }), { description = "Resize window down" })
hl.bind("CTRL + ALT + Left",  hl.dsp.window.resize({ x = -50, y = 0,  relative = true }), { description = "Resize window left" })
hl.bind("CTRL + ALT + Right", hl.dsp.window.resize({ x = 50,  y = 0,  relative = true }), { description = "Resize window right" })

------------------------------------
---- MOUSE / AXIS BINDS ----
------------------------------------

-- SUPER + drag: move floating window; SUPER + right-drag: resize.
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Axis binds: scroll up -> previous occupied tag, scroll down -> next.
hl.bind(mainMod .. " + mouse_up",   function() tags.focus_occupied(-1) end, { description = "Previous occupied tag (scroll)" })
hl.bind(mainMod .. " + mouse_down", function() tags.focus_occupied(1) end,  { description = "Next occupied tag (scroll)" })

------------------------------------
---- SCREENSHOT / RECORDING ----
------------------------------------

-- Region screenshotting
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd([[sh -c 'grim -g "$(slurp)" - | wl-copy']]), { description = "Region screenshot to clipboard" })

-- GPU Screen Recorder (ShadowPlay-style overlay)
hl.bind("ALT + Z",   hl.dsp.exec_cmd("gsr-ui-cli toggle-show"), { description = "Toggle recording overlay" })
hl.bind("ALT + F9",  hl.dsp.exec_cmd("gsr-ui-cli toggle-record"), { description = "Start/stop recording" })
hl.bind("ALT + F10", hl.dsp.exec_cmd("gsr-ui-cli replay-save"), { description = "Save instant replay" })

------------------------------------
---- HARDWARE / MEDIA KEYS ----
------------------------------------

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
