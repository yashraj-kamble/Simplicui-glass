hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.gesture({
    fingers = 3,
    direction = "up",
    action = function()
        hl.dispatch(hl.dsp.exec_cmd("walker -t macos-launchpad -s launchpad"))
    end,
})

hl.gesture({
    fingers = 3,
    direction = "down",
    action = function()
        hl.dispatch(hl.dsp.exec_cmd("walker -t macos-glass"))
    end,
})

hl.gesture({ fingers = 2, direction = "pinch", action = "fullscreen" })

hl.gesture({ fingers = 4, direction = "down", action = "close" })
