-- Monitors and per-monitor tag workspaces.
-- Mirrors mango/monitors.conf: Mango tags are per-monitor, while Hyprland
-- workspaces are global, so each monitor gets its own named workspace set:
--   DP-1_1 .. DP-1_9 and HDMI-A-1_1 .. HDMI-A-1_9

local outputs = {
    { name = "DP-1",     mode = "1920x1080@144", position = "0x0",    layout = "dwindle"  },
    { name = "HDMI-A-1", mode = "1920x1080@60",  position = "1920x0", layout = "dwindle"  },
}

local tag_count = 9

for _, output in ipairs(outputs) do
    hl.monitor({
        output   = output.name,
        mode     = output.mode,
        position = output.position,
        scale    = 1,
    })

    for tag = 1, tag_count do
        -- Mango: tag 2 on DP-1 uses scroller; everything else is dwindle.
        local layout = output.layout
        if output.name == "DP-1" and tag == 2 then
            layout = "scrolling"
        end

        hl.workspace_rule({
            workspace = output.name .. "_" .. tag,
            monitor   = output.name,
            layout    = layout,
            -- Tag 1 is the default workspace on each monitor.
            default   = tag == 1,
        })
    end
end
