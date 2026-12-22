local outputs = {
    { name = "DP-1",     mode = "1920x1080@144", position = "0x0",    layout = "dwindle", base = 0 },
    { name = "HDMI-A-1", mode = "1920x1080@60",  position = "1920x0", layout = "dwindle", base = 10 },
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
        hl.workspace_rule({
            workspace = tostring(output.base + tag),
            monitor   = output.name,
            layout    = output.layout,
            -- Tag 1 is the default workspace on each monitor.
            default   = tag == 1,
        })
    end
end
