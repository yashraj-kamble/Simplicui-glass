-- window.lua
-- Converted from window.conf
-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/

-- All rules in the original window.conf were commented out.
-- Kept here (still disabled) in case you want to re-enable them later.

-- hl.window_rule({
--     name  = "float-blueman-manager",
--     match = { class = "blueman-manager" },
--     float = true,
--     move  = "1403 29",
--     size  = "500 300",
-- })

-- hl.window_rule({
--     name  = "float-nm-connection-editor",
--     match = { class = "nm-connection-editor" },
--     float = true,
--     move  = "1450 29",
--     size  = "300 500",
-- })

hl.window_rule({
    name  = "duckai-sidebar",
    match = { class = "(pake-duckai|duckai)" },
    float = true,
    size  = "420 1040",                          -- Width: 420px, Height: below Waybar
    move  = "1497 35",                           -- Right side: 1920 total width - 420 - 3px gap
    pin   = true,                               -- Visible on all workspaces
})

hl.window_rule({
    name  = "gloobus-preview",
    match = { class = "Gloobus-preview" },
    float = true,                            -- Visible on all workspaces
})

hl.window_rule({
    name    = "localsend-glass",
    match   = { class = "^(org\\.localsend\\.localsend_app)$" },
    opacity = "0.84 0.80",
})
