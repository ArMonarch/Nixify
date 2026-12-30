-- Minimal Hyprland 0.57 config: scrolling layout, quick animations, no blur or shadows, Islé title bars.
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
		snap = { enabled = true },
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
		explicit_column_widths = "0.5, 0.8",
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
		kb_options = "compose:ralt",
		-- click to focus, like niri; hovering only routes the pointer
		follow_mouse = 2,
		touchpad = { natural_scroll = true },
	},

	-- start the cursor on the primary monitor, once at login; later hotplugs leave
	-- it alone. A host without it (the VM) just keeps the first monitor.
	-- no_warps off: the cursor moves to the window that takes focus;
	-- workspace switches need their own setting for it
	cursor = { default_monitor = primary_monitor, no_warps = false, warp_on_change_workspace = 1 },
	opengl = { nvidia_anti_flicker = true },
})

-------------------------------------------------------------------------------
--- PLUGINS
-------------------------------------------------------------------------------

-- True when plugins is a table and every entry in it (name -> .so path) is
-- a path to a file that exists and can be read.
local function verify_plugins(plugins)
	if type(plugins) ~= "table" then
		return false
	end
	for _, path in pairs(plugins) do
		if type(path) ~= "string" then
			return false
		end
		local file = io.open(path, "rb")
		if file == nil then
			return false
		end
		file:close()
	end
	return true
end

local has_plugins, plugins = pcall(require, "plugins")
if has_plugins and verify_plugins(plugins) then
	for _, path in pairs(plugins) do
		hl.plugin.load(path)
	end
end

-- True when palette is a table with all sixteen base16 colors, base00 to
-- base0F, each a string (colorscheme.lua writes them as "0xAARRGGBB").
local function verify_palette(palette)
	if type(palette) ~= "table" then
		return false
	end
	for i = 0, 15 do
		if type(palette[string.format("base%02X", i)]) ~= "string" then
			return false
		end
	end
	return true
end

local has_palette, palette = pcall(require, "colorscheme")
if has_palette and verify_palette(palette) then
	hl.config({ plugin = { isle = palette } })
end

-------------------------------------------------------------------------------
--- ANIMATIONS
-------------------------------------------------------------------------------

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 2, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2, bezier = "easeOutQuint", style = "popin 90%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "easeOutQuint", style = "popin 90%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2, bezier = "easeOutQuint", style = "slidevert" })

-------------------------------------------------------------------------------
--- WINDOW RULES
-------------------------------------------------------------------------------

-- A floating window's size on close is kept for the next window of the same
-- app, keyed on class and title: used when it opens floating, or is floated from
-- tiled before its title changes. In memory, so a Hyprland restart forgets it.
hl.window_rule({
	name = "remember-float-size",
	match = { class = ".*" },
	persistent_size = true,
})

hl.window_rule({
	name = "no-isle-decorations-chrome",
	match = { class = "^google-chrome$" },
	tag = "+no-isle-decorations",
})

hl.window_rule({
	name = "no-isle-decorations-firefox",
	match = { class = "^(firefox|firefox-nightly)$" },
	tag = "+no-isle-decorations",
})

hl.window_rule({
	name = "no-isle-decorations-ladybird",
	match = { class = "^org\\.ladybird\\.Ladybird$" },
	tag = "+no-isle-decorations",
})

hl.window_rule({
	name = "no-isle-decorations-zed",
	match = { class = "^dev\\.zed\\.Zed$" },
	tag = "+no-isle-decorations",
})

-- my own apps, whatever comes after dev.seiren.
hl.window_rule({
	name = "float-dev-seiren",
	match = { class = "^dev\\.seiren\\..*$" },
	float = true,
	center = true,
})

-------------------------------------------------------------------------------
--- KEYBINDINGS
-------------------------------------------------------------------------------

local mod = "SUPER"

-- column and scrolling actions go to the scrolling layout
local layout = hl.dsp.layout
local window = hl.dsp.window

-- launcher
hl.bind("ALT + Space", hl.dsp.exec_cmd("vicinae toggle"))

-- volume, media and brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05+ -l 1.0"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.05-"),
	{ locked = true, repeating = true }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("playerctl stop"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("brightnessctl --class=backlight set +10%"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("brightnessctl --class=backlight set 10%-"),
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
-- monitors off/on; the same key wakes them, since key_press_enables_dpms is off
hl.bind("CTRL + SHIFT + Escape", hl.dsp.dpms({ action = "toggle" }))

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

-------------------------------------------------------------------------------
--- Workspace Layout Toggle (Scrolling / Floating)
-------------------------------------------------------------------------------

-- Floating workspaces by id, kept in a file: a config reload clears all Lua
-- state, and XDG_RUNTIME_DIR is wiped at logout. The shell reads the same file
-- for its square (scrolling) / circle (floating) workspace icon.
local FLOATING_WORKSPACES_DIRECTORY = os.getenv("XDG_RUNTIME_DIR") .. "/state/hyprland"
local FLOATING_WORKSPACES_FILE = FLOATING_WORKSPACES_DIRECTORY .. "/floating_workspaces_file"

local floating_workspaces = {}

-- Load the file on hyrpland into to an lua table
local initial_file = io.open(FLOATING_WORKSPACES_FILE, "r")
if initial_file then
	for line in initial_file:lines() do
		local id = tonumber(line)
		if id then
			floating_workspaces[id] = true
		end
	end
	initial_file:close()
end

local floating_workspaces_save = function()
	os.execute("mkdir -p '" .. FLOATING_WORKSPACES_DIRECTORY .. "'")
	local file = io.open(FLOATING_WORKSPACES_FILE, "w")
	if not file then
		return
	end
	for id in pairs(floating_workspaces) do
		file:write(id, "\n")
	end
	file:close()
end

-- "toggle" only when the state differs: float's action values are not validated
local window_set_floating = function(target)
	if not target.floating then
		hl.dispatch(window.float({ action = "toggle", window = target }))
	end
end
local window_unset_floating = function(target)
	if target.floating then
		hl.dispatch(window.float({ action = "toggle", window = target }))
	end
end

-- Global, so scripts and the shell can call it over IPC:
--   hyprctl eval 'WorkspaceToggleFloating()'   -- active workspace
--   hyprctl eval 'WorkspaceToggleFloating(3)'  -- workspace 3
function WorkspaceToggleFloating(id)
	local workspace
	if id then
		workspace = hl.get_workspace(id)
	else
		workspace = hl.get_active_workspace()
	end
	if not workspace or workspace.special then
		return
	end

	-- if workspace is in floating_workspaces[id] then the workspace is floating
	-- should_float is compliment of floating_workspaces[id]
	local should_float = not floating_workspaces[workspace.id]
	floating_workspaces[workspace.id] = should_float or nil
	for _, it in ipairs(hl.get_workspace_windows(workspace)) do
		if should_float then
			window_set_floating(it)
		else
			window_unset_floating(it)
		end
	end
	floating_workspaces_save()

	-- tells the shell to redraw the workspace's square/circle icon
	hl.dispatch(
		hl.dsp.event("workspace_layout>>" .. workspace.id .. "," .. (should_float and "floating" or "scrolling"))
	)
end

-- windows opened on a floating workspace float
hl.on("window.open", function(new_window)
	if new_window and new_window.workspace and floating_workspaces[new_window.workspace.id] then
		window_set_floating(new_window)
	end
end)

-- windows moved into a floating workspace float; moved out, they stay as they are
hl.on("window.move_to_workspace", function(moved_window)
	if moved_window and moved_window.workspace and floating_workspaces[moved_window.workspace.id] then
		window_set_floating(moved_window)
	end
end)

-- A removed workspace's id can come back as a new workspace: that one starts
-- scrolling. The removed workspace arrives expired, so its id can't be read:
-- drop every saved id that no longer has a workspace instead, and resync the file.
hl.on("workspace.removed", function()
	for id in pairs(floating_workspaces) do
		if not hl.get_workspace(id) then
			floating_workspaces[id] = nil
		end
	end
	floating_workspaces_save()
end)
