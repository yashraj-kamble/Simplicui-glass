hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

local active_walker = nil

local function toggle_or_switch(mode, cmd)
    local open_layers = hl.get_layers({ namespace = "walker" })
    local is_open = open_layers and #open_layers > 0

    if not is_open then
        active_walker = mode
        hl.dispatch(hl.dsp.exec_cmd(cmd))
    elseif active_walker == mode then
        active_walker = nil
        hl.dispatch(hl.dsp.exec_cmd("walker -q"))
    else
        active_walker = mode
        hl.dispatch(hl.dsp.exec_cmd("sh -c 'walker -q; sleep 0.12; exec " .. cmd .. "'"))
    end
end

local function guarded_vertical_swipe(mode, cmd)
    local dx, dy = 0, 0
    return {
        start = function()
            dx, dy = 0, 0
        end,
        update = function(e)
            if e and e.delta then
                dx = dx + (e.delta.x or 0)
                dy = dy + (e.delta.y or 0)
            end
        end,
        finish = function(e)
            if e and e.cancelled then
                return
            end
            if math.abs(dy) >= 45 and math.abs(dy) > math.abs(dx) * 1.2 then
                toggle_or_switch(mode, cmd)
            end
        end,
    }
end

hl.gesture({
    fingers = 3,
    direction = "up",
    action = guarded_vertical_swipe("launchpad", "walker -t macos-launchpad -s launchpad"),
})

hl.gesture({
    fingers = 3,
    direction = "down",
    action = guarded_vertical_swipe("spotlight", "walker -t macos-glass"),
})

hl.gesture({ fingers = 2, direction = "pinch", action = "fullscreen" })

hl.gesture({ fingers = 4, direction = "down", action = "close" })
