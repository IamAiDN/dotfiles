-- Helpers for Mango-style per-monitor tags.
-- Workspace names are "<monitor>_<tag>" (see monitors.lua).

local M = {}

M.outputs = { "DP-1", "HDMI-A-1" }
M.tag_count = 9

function M.ws_name(output, tag)
    return output .. "_" .. tag
end

local function active_monitor()
    return hl.get_active_monitor()
end

local function active_monitor_name()
    local mon = active_monitor()
    return mon and mon.name or M.outputs[1]
end

local function parse_tag(ws)
    if not ws then
        return nil
    end
    local name = ws.addressable_name or ws.name or ""
    return tonumber(name:match("_(%d+)$"))
end

local function current_tag()
    local ws = hl.get_active_workspace()
    if not ws then
        return nil, active_monitor_name(), nil
    end
    local out = (ws.monitor and ws.monitor.name) or active_monitor_name()
    return parse_tag(ws), out, ws
end

local function has_clients(output, tag)
    local ws = hl.get_workspace(M.ws_name(output, tag))
    return ws ~= nil and not ws.is_empty
end

function M.focus(output, tag)
    if tag < 1 or tag > M.tag_count then
        return
    end
    hl.dispatch(hl.dsp.focus({ workspace = M.ws_name(output, tag) }))
end

function M.focus_tag(tag)
    M.focus(active_monitor_name(), tag)
end

function M.move_to_tag(tag)
    if tag < 1 or tag > M.tag_count then
        return
    end
    local out = active_monitor_name()
    hl.dispatch(hl.dsp.window.move({
        workspace = M.ws_name(out, tag),
        follow    = true,
    }))
end

-- viewtoleft / viewtoright (no wrap, like Mango's numbered tags)
function M.focus_step(delta)
    local tag, out = current_tag()
    if not tag then
        return
    end
    M.focus(out, tag + delta)
end

-- viewtoleft_have_client / viewtoright_have_client
function M.focus_occupied(delta)
    local tag, out = current_tag()
    if not tag then
        return
    end
    local t = tag + delta
    while t >= 1 and t <= M.tag_count do
        if has_clients(out, t) then
            M.focus(out, t)
            return
        end
        t = t + delta
    end
end

-- tagtoleft / tagtoright: swap the current tag's windows with the neighbour.
function M.swap_tag(delta)
    local tag, out = current_tag()
    if not tag then
        return
    end
    local target = tag + delta
    if target < 1 or target > M.tag_count then
        return
    end

    local here_name = M.ws_name(out, tag)
    local there_name = M.ws_name(out, target)

    -- Snapshot windows on both tags before moving anything.
    local here_windows = hl.get_workspace_windows(here_name) or {}
    local there_windows = hl.get_workspace_windows(there_name) or {}

    for _, win in ipairs(here_windows) do
        hl.dispatch(hl.dsp.window.move({ window = win, workspace = there_name, follow = false }))
    end
    for _, win in ipairs(there_windows) do
        hl.dispatch(hl.dsp.window.move({ window = win, workspace = here_name, follow = false }))
    end

    -- Follow the tag that now holds the previously active windows.
    M.focus(out, target)
end

local function sorted_monitors()
    local mons = hl.get_monitors() or {}
    table.sort(mons, function(a, b)
        if a.x == b.x then
            return a.y < b.y
        end
        return a.x < b.x
    end)
    return mons
end

local function neighbour_monitor(direction)
    local active = active_monitor()
    if not active then
        return nil
    end
    local mons = sorted_monitors()
    local idx
    for i, mon in ipairs(mons) do
        if mon.name == active.name then
            idx = i
            break
        end
    end
    if not idx then
        return nil
    end
    local target = (direction == "left") and (idx - 1) or (idx + 1)
    return mons[target]
end

-- focusmon left/right (focus_cross_monitor=0: no fallback at the edge)
function M.focus_monitor(direction)
    local target = neighbour_monitor(direction)
    if not target then
        return
    end
    hl.dispatch(hl.dsp.focus({ monitor = target.name }))
end

-- tagmon left/right: move the current tag's windows to the same tag number
-- on the neighbouring monitor and focus it there.
function M.move_tag_to_monitor(direction)
    local tag, out = current_tag()
    if not tag then
        return
    end
    local target = neighbour_monitor(direction)
    if not target then
        return
    end

    local here_name = M.ws_name(out, tag)
    local there_name = M.ws_name(target.name, tag)
    local wins = hl.get_workspace_windows(here_name) or {}
    for _, win in ipairs(wins) do
        hl.dispatch(hl.dsp.window.move({ window = win, workspace = there_name, follow = false }))
    end
    M.focus(target.name, tag)
end

-- switch_layout: cycle the current tag through the layouts Mango offers.
function M.cycle_layout()
    local layouts = { "dwindle", "scrolling", "master", "monocle" }
    local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
    if not ws then
        return
    end
    local next_layout = layouts[1]
    for i, layout in ipairs(layouts) do
        if layout == ws.tiled_layout then
            next_layout = layouts[(i % #layouts) + 1]
            break
        end
    end
    hl.workspace_rule({
        workspace = ws.addressable_name,
        layout    = next_layout,
    })
end

return M
