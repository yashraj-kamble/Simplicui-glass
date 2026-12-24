---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "ghostty"
local fileManager = "nemo"
local menu        = "walker -t glass"
local browser     = "/opt/zen-browser-bin/zen-bin --private-window"
local ai          = "duckai-sidebar --toggle"
local voicetyping = "vocalinux --wayland"
local mainMod = "SUPER" -- Sets "Windows" key as main modifier

-----------------------------
---- APPS & LAUNCHERS -------
-----------------------------

hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(menu))
hl.bind("Control_R",           hl.dsp.exec_cmd(menu))
hl.bind("grave",               hl.dsp.exec_cmd("walker -n -m clipboard -t glass-clipboard"))

hl.bind(mainMod .. " + Q",     hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + W",     hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B",     hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + A",     hl.dsp.exec_cmd(ai))
hl.bind("SHIFT_R",           hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + R",     hl.dsp.exec_cmd("__GLX_VENDOR_LIBRARY_NAME=nvidia /opt/resolve/bin/resolve"))
-- hl.bind("XF86Calculator",   hl.dsp.exec_cmd("firefox"))

----------------------------------
---- SCREENSHOTS & UTILITIES -----
----------------------------------

hl.bind(mainMod .. " + Print", function()
    hl.dispatch(hl.dsp.exec_cmd("grim -t jpeg -q 100"))
    hl.notification.create({ text = "Screenshot captured", timeout = 3000, icon = "ok" })
end)
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd('grim -t jpeg -q 100 -g "$(slurp)"'))

hl.bind(mainMod .. " + O", hl.dsp.exec_cmd("hyprctl reload"))
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("pkill -f '/home/dell/Mignification1/run_magnifier_hyprland.sh'"))

-----------------------------
---- WINDOW MANAGEMENT ------
-----------------------------

hl.bind(mainMod .. " + C",     hl.dsp.window.close())
hl.bind("END",                 hl.dsp.window.close())
hl.bind(mainMod .. " + F",     hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + V",     hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P",     hl.dsp.window.pseudo())     -- dwindle
-- hl.bind(mainMod .. " + J",  hl.dsp.layout("togglesplit")) -- dwindle

hl.bind(mainMod .. " + Tab",   hl.dsp.window.cycle_next())
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

------------------------------------
---- WORKSPACES & SCRATCHPAD -------
------------------------------------

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Special workspace (scratchpad)
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-----------------------------
---- MOUSE CONTROLS ---------
-----------------------------

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })

-----------------------------
---- SYSTEM & SESSION -------
-----------------------------

hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("pkill -KILL -u $USER"))

-------------------------------------
---- MEDIA, VOLUME & BRIGHTNESS -----
-------------------------------------

-- Laptop multimedia keys for volume and LCD brightness (progress-bar notifications)
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh up"),      { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh down"),    { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh mute"),    { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("~/.config/hypr/scripts/volume.sh micmute"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("~/.config/hypr/scripts/brightness.sh up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("~/.config/hypr/scripts/brightness.sh down"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

local dictation_cookie = "/tmp/nerd-dictation-cookie"

hl.bind("XF86Calculator", hl.dsp.exec_cmd("bash -c 'if pgrep -f \"[n]erd-dictation\" >/dev/null; then pkill -f \"[n]erd-dictation\"; notify-send \"Dictation stopped\"; else ~/.config/nerd-dictation/nerd-dictation begin --simulate-input-tool WTYPE >> /tmp/nerd-dictation.log 2>&1; fi'"))