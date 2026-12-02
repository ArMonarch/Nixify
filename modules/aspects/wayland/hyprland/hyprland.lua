-- Minimal Hyprland 0.55 config: scrolling layout, no blur, shadows, animations or plugins.
-- API reference: example/hyprland.lua in the Hyprland source.

hl.env("XCURSOR_THEME", "BreezeX-RosePine-Linux", true)
hl.env("XCURSOR_SIZE", "16", true)

hl.monitor({
  output   = "",
  mode     = "preferred",
  position = "auto",
  -- "auto" guesses 2 on the VM (its virtual monitor reports no physical size)
  scale    = 1,
})

hl.config({
  general = {
    layout      = "scrolling",
    gaps_in     = 3,
    gaps_out    = 3,
    border_size = 1,
    col         = {
      active_border   = { colors = { "rgb(80c8ff)", "rgb(c7ff7f)" }, angle = 45 },
      inactive_border = { colors = { "rgb(505050)", "rgb(808080)" }, angle = 45 },
    },
  },

  decoration = {
    rounding = 0,
    shadow   = { enabled = false },
    blur     = { enabled = false },
  },

  animations = { enabled = false },

  -- niri's default-column-width and preset-column-widths (Mod+R cycles them)
  scrolling = {
    column_width             = 0.8,
    explicit_column_widths   = "0.5, 0.9",
    fullscreen_on_one_column = false,
  },

  misc = {
    force_default_wallpaper = 0,
    disable_hyprland_logo   = true,
  },

  input = {
    numlock_by_default = true,
    -- click to focus, like niri; hovering only routes the pointer
    follow_mouse       = 2,
    touchpad           = { natural_scroll = true },
  },
})

-------------------------------------------------------------------------------
--- KEYBINDINGS
-------------------------------------------------------------------------------

local mod      = "SUPER"

-- column and scrolling actions go to the scrolling layout
local exec_cmd = hl.dsp.exec_cmd
local layout   = hl.dsp.layout
local window   = hl.dsp.window

-- launcher
hl.bind("ALT + Space", exec_cmd("vicinae toggle"))

-- terminal, so a broken launcher never locks you out
hl.bind(mod .. " + Return", exec_cmd("ghostty"))

-- volume, media and brightness
hl.bind("XF86AudioRaiseVolume", exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05+ -l 1.0"),
  { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05-"),
  { locked = true, repeating = true })
hl.bind("XF86AudioMute", exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86AudioPlay", exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioStop", exec_cmd("playerctl stop"), { locked = true })
hl.bind("XF86AudioPrev", exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioNext", exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86MonBrightnessUp", exec_cmd("brightnessctl --class=backlight set +10%"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", exec_cmd("brightnessctl --class=backlight set 10%-"),
  { locked = true, repeating = true })

hl.bind(mod .. " + Q", window.close())

-- focus: columns left/right, windows within the column up/down
hl.bind(mod .. " + H", layout("focus l"))
hl.bind(mod .. " + L", layout("focus r"))
hl.bind(mod .. " + J", layout("focus d"))
hl.bind(mod .. " + K", layout("focus u"))

-- move: swap columns left/right, windows within the column up/down
hl.bind(mod .. " + SHIFT + H", layout("swapcol l"))
hl.bind(mod .. " + SHIFT + L", layout("swapcol r"))
hl.bind(mod .. " + SHIFT + J", window.move({ direction = "down" }))
hl.bind(mod .. " + SHIFT + K", window.move({ direction = "up" }))

-- monitors
hl.bind(mod .. " + CTRL + H", hl.dsp.focus({ monitor = "l" }))
hl.bind(mod .. " + CTRL + J", hl.dsp.focus({ monitor = "d" }))
hl.bind(mod .. " + CTRL + K", hl.dsp.focus({ monitor = "u" }))
hl.bind(mod .. " + CTRL + L", hl.dsp.focus({ monitor = "r" }))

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

-- columns
hl.bind(mod .. " + BracketLeft", layout("consume_or_expel prev"))
hl.bind(mod .. " + BracketRight", layout("consume_or_expel next"))
hl.bind(mod .. " + Comma", layout("consume"))
hl.bind(mod .. " + Period", layout("expel"))

-- sizing
hl.bind(mod .. " + R", layout("colresize +conf"))
hl.bind(mod .. " + Minus", layout("colresize -0.1"))
hl.bind(mod .. " + Equal", layout("colresize +0.1"))
hl.bind(mod .. " + F", window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + SHIFT + F", window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + SHIFT + C", layout("center"))
hl.bind(mod .. " + CTRL + C", layout("fit visible"))

-- session
hl.bind("CTRL + ALT + Delete", hl.dsp.exit())
hl.bind(mod .. " + SHIFT + P", hl.dsp.dpms({ action = "off" }))
