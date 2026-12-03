-- Minimal Hyprland 0.57 config: scrolling layout, quick animations, no blur, shadows or plugins.
-- API reference: example/hyprland.lua in the Hyprland source.

hl.env("XCURSOR_THEME", "BreezeX-RosePine-Linux", true)
hl.env("XCURSOR_SIZE", "24", true)

-- the primary monitor: where the cursor starts
local primary_monitor = "eDP-1"

-- every monitor, whatever its connector name: native mode, no scaling
-- Reference: https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
  output = "",
  mode = "preferred",
  position = "auto",
  scale = 1,
})

hl.config({
  general = {
    layout = "scrolling",
    gaps_in = 3,
    gaps_out = 1,
    border_size = 1,
    col = {
      active_border = { colors = { "rgb(80c8ff)", "rgb(c7ff7f)" }, angle = 45 },
      inactive_border = { colors = { "rgb(505050)", "rgb(808080)" }, angle = 45 },
    },
    resize_on_border = true,
  },

  decoration = {
    rounding = 5,
    shadow = { enabled = false },
    blur = { enabled = false },
  },

  animations = { enabled = true },

  -- niri's default-column-width and preset-column-widths (Mod+R cycles them)
  scrolling = {
    column_width = 0.8,
    explicit_column_widths = "0.5, 0.9",
    fullscreen_on_one_column = false,
    wrap_focus = false,
    wrap_swapcol = false,
  },

  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo = true,
  },

  input = {
    numlock_by_default = true,
    -- click to focus, like niri; hovering only routes the pointer
    follow_mouse = 2,
    touchpad = { natural_scroll = true },
  },

  -- start the cursor on the primary monitor, once at login; later hotplugs leave
  -- it alone. A host without it (the VM) just keeps the first monitor.
  cursor = { default_monitor = primary_monitor },
  opengl = { nvidia_anti_flicker = true },
})

-------------------------------------------------------------------------------
--- ANIMATIONS
-------------------------------------------------------------------------------

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 2, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2, bezier = "easeOutQuint", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "easeOutQuint", style = "popin 90%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "easeOutQuint", style = "slidevert" })

-------------------------------------------------------------------------------
--- KEYBINDINGS
-------------------------------------------------------------------------------

local mod = "SUPER"

-- column and scrolling actions go to the scrolling layout
local exec_cmd = hl.dsp.exec_cmd
local layout = hl.dsp.layout
local window = hl.dsp.window

-- launcher
hl.bind("ALT + Space", exec_cmd("vicinae toggle"))

-- terminal, so a broken launcher never locks you out
hl.bind(mod .. " + Return", exec_cmd("ghostty"))

-- volume, media and brightness
hl.bind(
  "XF86AudioRaiseVolume",
  exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05+ -l 1.0"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86AudioLowerVolume",
  exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05-"),
  { locked = true, repeating = true }
)
hl.bind("XF86AudioMute", exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86AudioPlay", exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioStop", exec_cmd("playerctl stop"), { locked = true })
hl.bind("XF86AudioPrev", exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioNext", exec_cmd("playerctl next"), { locked = true })
hl.bind(
  "XF86MonBrightnessUp",
  exec_cmd("brightnessctl --class=backlight set +10%"),
  { locked = true, repeating = true }
)
hl.bind(
  "XF86MonBrightnessDown",
  exec_cmd("brightnessctl --class=backlight set 10%-"),
  { locked = true, repeating = true }
)

hl.bind(mod .. " + Q", window.close())

-- workspaces on this monitor; "r" counts empty ones, like niri's trailing empty workspace
hl.bind(mod .. " + U", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mod .. " + I", hl.dsp.focus({ workspace = "r+1" }))
for i = 1, 9 do
  hl.bind(mod .. " + " .. i, hl.dsp.focus({ workspace = i }))
end

-- mouse wheel: vertical walks workspaces, horizontal walks columns
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mod .. " + mouse_up", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mod .. " + SHIFT + mouse_down", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind(mod .. " + SHIFT + mouse_up", hl.dsp.window.move({ workspace = "r-1" }))
hl.bind(mod .. " + mouse_right", layout("focus r"))
hl.bind(mod .. " + mouse_left", layout("focus l"))
hl.bind(mod .. " + SHIFT + mouse_right", layout("swapcol r"))
hl.bind(mod .. " + SHIFT + mouse_left", layout("swapcol l"))

-- drag to move, right-drag to resize (niri does this without config)
hl.bind(mod .. " + mouse:272", window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", window.resize(), { mouse = true })

-- sizing
hl.bind(mod .. " + R", layout("colresize +conf"))
hl.bind(mod .. " + Minus", layout("colresize -0.1"))
hl.bind(mod .. " + Equal", layout("colresize +0.1"))
hl.bind(mod .. " + F", window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + SHIFT + F", window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + SHIFT + C", layout("center"))

hl.bind(mod .. " + SHIFT + V", window.float({ action = "toggle" }))

-- session
hl.bind("CTRL + ALT + Delete", hl.dsp.exit())
hl.bind(mod .. " + SHIFT + P", hl.dsp.dpms({ action = "off" }))

-------------------------------------------------------------------------------
--- Windows + Workspace Movement KeyBinds
-------------------------------------------------------------------------------

local focus_window_or_workspace_up = function()
  local w = hl.get_active_window()
  local l = w and not w.floating and w.layout
  if type(l) == "table" and l.name == "scrolling" and l.index_in_column > 0 then
    hl.dispatch(layout("focus u"))
  else
    hl.dispatch(hl.dsp.focus({ workspace = "r-1" }))
  end
end
local focus_window_or_workspace_down = function()
  local w = hl.get_active_window()
  local l = w and not w.floating and w.layout
  if type(l) == "table" and l.name == "scrolling" and l.index_in_column < #l.column.windows - 1 then
    hl.dispatch(layout("focus d"))
  else
    hl.dispatch(hl.dsp.focus({ workspace = "r+1" }))
  end
end

local move_window_up_to_workspace_up = function()
  local w = hl.get_active_window()
  local l = w and not w.floating and w.layout
  if type(l) == "table" and l.name == "scrolling" and l.index_in_column > 0 then
    hl.dispatch(window.move({ direction = "up" }))
  else
    hl.dispatch(window.move({ workspace = "r-1" }))
  end
end
local move_window_down_to_workspace_down = function()
  local w = hl.get_active_window()
  local l = w and not w.floating and w.layout
  if type(l) == "table" and l.name == "scrolling" and l.index_in_column < #l.column.windows - 1 then
    hl.dispatch(window.move({ direction = "down" }))
  else
    hl.dispatch(window.move({ workspace = "r+1" }))
  end
end

-- focus: columns left/right, windows within the column up/down
hl.bind(mod .. " + H", layout("focus l"))
hl.bind(mod .. " + J", focus_window_or_workspace_down)
hl.bind(mod .. " + K", focus_window_or_workspace_up)
hl.bind(mod .. " + L", layout("focus r"))

-- move: swap columns left/right, windows within the column up/down
hl.bind(mod .. " + SHIFT + H", layout("swapcol l"))
hl.bind(mod .. " + SHIFT + J", move_window_down_to_workspace_down)
hl.bind(mod .. " + SHIFT + K", move_window_up_to_workspace_up)
hl.bind(mod .. " + SHIFT + L", layout("swapcol r"))

-- focus the monitor to the left/right
hl.bind(mod .. " + CTRL + H", hl.dsp.focus({ monitor = "l" }))
hl.bind(mod .. " + CTRL + J", hl.dsp.focus({ monitor = "d" }))
hl.bind(mod .. " + CTRL + K", hl.dsp.focus({ monitor = "u" }))
hl.bind(mod .. " + CTRL + L", hl.dsp.focus({ monitor = "r" }))

-- columns
hl.bind(mod .. " + BracketLeft", layout("consume_or_expel prev"))
hl.bind(mod .. " + BracketRight", layout("consume_or_expel next"))
