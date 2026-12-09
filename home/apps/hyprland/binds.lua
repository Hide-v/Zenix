---@diagnostic disable: undefined-global

local mod = "SUPER"
local ipc = "noctalia msg "

local terminal = "kitty"
local browser = "google-chrome-stable"

-- Application launchers
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
local _F_browser = { description = "Launch browser" }
hl.bind(mod .. " + B", hl.dsp.exec_cmd(browser), _F_browser)

-- File manager
-- --toggle：窗口在前台就关掉，否则拉起/前置，正好适合按键。
local _F_files = { description = "Toggle file manager" }
hl.bind(mod .. " + E", hl.dsp.exec_cmd("bennu --toggle"), _F_files)

-- Noctalia IPC panels and window switcher
hl.bind("CTRL + Return", hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"))
hl.bind(mod .. " + S", hl.dsp.exec_cmd(ipc .. "panel-toggle control-center"))
hl.bind(mod .. " + comma", hl.dsp.exec_cmd(ipc .. "settings-toggle"))
hl.bind(mod .. " + V", hl.dsp.exec_cmd(ipc .. "panel-toggle clipboard"))
hl.bind("ALT + Tab", hl.dsp.exec_cmd(ipc .. "window-switcher"))

-- Noctalia IPC wallpaper and theme
hl.bind(mod .. "+ ALT + right", hl.dsp.exec_cmd(ipc .. "wallpaper-next"))
hl.bind(mod .. "+ ALT + left", hl.dsp.exec_cmd(ipc .. "wallpaper-previous"))
hl.bind(mod .. "+ R", hl.dsp.exec_cmd(ipc .. "theme-mode-toggle"))

-- Session controls
hl.bind(mod .. " + L", hl.dsp.exec_cmd("qylock-lock"))
_F = { description = "[Window Management] logout menu" }
hl.bind("CTRL + ALT + Q", hl.dsp.exec_cmd(ipc .. " panel-toggle session"), _F)

-- Noctalia IPC audio
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(ipc .. "volume-up"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(ipc .. "volume-down"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(ipc .. "volume-mute"))

-- Noctalia IPC brightness
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(ipc .. "brightness-up"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. "brightness-down"))

-- Hyprland session
_F = { description = "[Window Management] exit hyprland session" }
hl.bind("CTRL + Delete", hl.dsp.exit(), _F)

-- Window management
_F = { description = "[window management] close focused window" }
hl.bind(mod .. " + Q", hl.dsp.window.close(), _F)
_F = { description = "[Window Management] kill focused window" }
hl.bind(mod .. " + ALT + F4", hl.dsp.window.kill(), _F)
_F = { description = "[Window Management] toggle float true" }
hl.bind(mod .. " + T", hl.dsp.window.float({ action = "toggle" }), _F)

-- Mouse controls
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Fullscreen and column width
local cycle_fullscreen = function()
	local active_window = assert(hl.get_active_window(), "no active window to toggle fullscreen")
	local current_state = tonumber(active_window.fullscreen) or 0
	local next_state = (current_state + 1) % 3
	hl.dispatch(hl.dsp.window.fullscreen_state({
		internal = next_state,
		client = next_state,
		window = active_window,
	}))
end
_F = { description = "[Window Management] cycle fullscreen" }
hl.bind(mod .. " + F", cycle_fullscreen, _F)
_F = { description = "[Scrolling] cycle column width (+conf)" }
hl.bind(mod .. " + SHIFT + F", hl.dsp.layout("colresize +conf"), _F)

-- Use layout-native focus for tiled windows in the scrolling layout.
local focus_window = function(direction)
	return function()
		local window = hl.get_active_window()
		local workspace = hl.get_active_workspace()
		if window and not window.floating and workspace and workspace.tiled_layout == "scrolling" then
			hl.dispatch(hl.dsp.layout("focus " .. direction:sub(1, 1)))
		else
			hl.dispatch(hl.dsp.focus({ direction = direction }))
		end
	end
end
_F = { description = "[Window Management|Change focus] focus left" }
hl.bind(mod .. " + left", focus_window("left"), _F)
_F = { description = "[Window Management|Change focus] focus right" }
hl.bind(mod .. " + right", focus_window("right"), _F)
_F = { description = "[Window Management|Change focus] focus up" }
hl.bind(mod .. " + up", focus_window("up"), _F)
_F = { description = "[Window Management|Change focus] focus down" }
hl.bind(mod .. " + down", focus_window("down"), _F)

-- Move and swap windows
-- Move floating windows by pixels and tiled windows by direction.
local move_window = function(dir, pix)
	local lut = { l = { -1, 0 }, r = { 1, 0 }, u = { 0, -1 }, d = { 0, 1 } }
	lut.left, lut.right, lut.up, lut.down = lut.l, lut.r, lut.u, lut.d
	local m = lut[dir]
	return function()
		local args = hl.get_active_window().floating and { x = m[1] * pix, y = m[2] * pix, relative = true }
			or { direction = dir }
		hl.dispatch(hl.dsp.window.move(args))
	end
end

local swap_window = function(dir)
	local lut = {
		l = "l",
		r = "r",
		u = "u",
		d = "d",
	}

	lut.left = lut.l
	lut.right = lut.r
	lut.up = lut.u
	lut.down = lut.d

	local direction = lut[dir]

	return function()
		hl.dispatch(hl.dsp.window.swap({
			direction = direction,
		}))
	end
end
_F = { description = "[window management|move active window] left", repeating = true }
hl.bind(mod .. " + SHIFT + left", move_window("l", 30), _F)
_F = { description = "[window management|move active window] right", repeating = true }
hl.bind(mod .. " + SHIFT + right", move_window("r", 30), _F)
_F = { description = "[window management|swap active window left]", repeating = true }
hl.bind(mod .. " + SHIFT + CTRL + left", swap_window("l"), _F)
_F = { description = "[window management|swap active window right]", repeating = true }
hl.bind(mod .. " + SHIFT + CTRL + right", swap_window("r"), _F)

-- Number row workspaces 1-10
for i = 1, 10 do
	local key = i % 10
	_F = { description = "[Workspaces|Navigation] navigate to workspace " .. i }
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }), _F)
	_F = { description = "[Workspaces|Move window to workspace] move focused window to workspace " .. i }
	hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }), _F)
end

-- Keypad workspaces 11-20
-- XKB keycodes keep KP1-KP0 independent of Num Lock.
local keypad_codes = { 87, 88, 89, 83, 84, 85, 79, 80, 81, 90 }
for i, keycode in ipairs(keypad_codes) do
	local key = "code:" .. keycode
	local workspace = i + 10
	hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = tostring(workspace) }), {
		description = "WS " .. workspace,
	})
	hl.bind(mod .. " + SHIFT + CTRL + " .. key, hl.dsp.window.move({ workspace = tostring(workspace) }), {
		description = "WS " .. workspace,
	})
end

-- Relative and empty workspaces
_F = { description = "[Workspaces|Navigation|Relative workspace] change active workspace forwards" }
hl.bind(mod .. " + CTRL + RIGHT", hl.dsp.focus({ workspace = "r+1" }), _F)
_F = { description = "[Workspaces|Navigation|Relative workspace] change active workspace backwards" }
hl.bind(mod .. " + CTRL + LEFT", hl.dsp.focus({ workspace = "r-1" }), _F)
_F = { description = "[Workspaces|Navigation] navigate to the nearest empty workspace" }
hl.bind(mod .. " + CTRL + DOWN", hl.dsp.focus({ workspace = "empty" }), _F)

_F = { description = "[Workspaces|Navigation|Mouse] next workspace" }
hl.bind(mod .. " + SHIFT + mouse_down", hl.dsp.focus({ workspace = "r+1" }), _F)
_F = { description = "[Workspaces|Navigation|Mouse] previous workspace" }
hl.bind(mod .. " + SHIFT + mouse_up", hl.dsp.focus({ workspace = "r-1" }), _F)

_F = { description = "[Workspaces|Move window to workspace|Relative workspace] move focused window to next workspace" }
hl.bind(mod .. " + CTRL + ALT + RIGHT", hl.dsp.window.move({ workspace = "r+1" }), _F)
_F = {
	description = "[Workspaces|Move window to workspace|Relative workspace] move focused window to previous workspace",
}
hl.bind(mod .. " + CTRL + ALT + LEFT", hl.dsp.window.move({ workspace = "r-1" }), _F)
