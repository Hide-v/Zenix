---@diagnostic disable: undefined-global

-- Displays
-- External display with HDR.
hl.monitor({
	output = "DP-2",
	mode = "2560x1440@165",
	position = "0x0",
	scale = 1.25,
	bitdepth = 10,
	supports_hdr = 1,
	supports_wide_color = 1,
	cm = "hdr",
	sdrbrightness = 1.2,
	sdrsaturation = 0.98,
	sdr_max_luminance = 150,
	sdr_min_luminance = 0.005,
})

-- Built-in laptop display.
hl.monitor({
	output = "eDP-1",
	mode = "1920x1080@144",
	position = "0x0",
	scale = 1.25,
	bitdepth = 10,
})
-- Virtual Machine display.
hl.monitor({
	output = "Virtual-1",
	mode = "1920x1080@144",
	position = "0x0",
	scale = 1.25,
	bitdepth = 10,
})

hl.config({
	-- Layout and spacing
	general = {
		layout = "scrolling",
		gaps_in = 5,
		gaps_out = 10,
	},
	scrolling = {
		column_width = 0.5,
		fullscreen_on_one_column = true,
		direction = "right",
		focus_fit_method = 1,
		follow_focus = true,
		explicit_column_widths = "0.5, 1.0",
	},

	-- Window appearance
	decoration = {
		screen_shader = "",
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		dim_inactive = false,
		rounding = 20,
		rounding_power = 2,
		shadow = {
			enabled = true,
			range = 4,
			render_power = 3,
			color = 0xee1a1a1a,
		},
		blur = {
			enabled = true,
			size = 3,
			passes = 2,
			vibrancy = 0.1696,
			special = false,
		},
	},

	-- Input and XWayland
	input = {
		numlock_by_default = true,
	},
	xwayland = {
		force_zero_scaling = true,
	},
})

-- Workspace animations
hl.animation({
	leaf = "workspaces",
	enabled = true,
	speed = 6,
	bezier = "default",
	style = "slidefadevert",
})
hl.curve("myepiccurve", { type = "bezier", points = { { 0.5, 0.9 }, { 0.1, 1.1 } } })

-- Session environment
-- The laptop has both i915 (card1) and nouveau (card0). Pin Aquamarine to the
-- Intel GPU so it never probes nouveau or falls back to the Wayland backend.
hl.env("AQ_DRM_DEVICES", "/dev/dri/card1")

hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")

hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_SCALE_FACTOR", "1.25")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "0")
hl.env("QT_ENABLE_HIGHDPI_SCALING", "0")

-- Session startup
hl.on("hyprland.start", function()
	hl.exec_cmd("noctalia")
	hl.exec_cmd("hypridle")
	hl.exec_cmd("fcitx5 -d")
	hl.exec_cmd("magpie tray") -- 只常驻菜单栏，不弹出主窗口
end)

-- Window geometry
hl.window_rule({
	name = "kitty_starting_width",
	match = { class = "^(kitty)$" },
	scrolling_width = 0.5,
	fullscreen_state = "0 0",
})

hl.window_rule({
	match = { class = "^(neovide)$" },
	float = true,
	size = { "monitor_w * 0.8", "monitor_h * 0.8" },
	center = true,
})

hl.window_rule({
	match = { class = "^(wechat)$" },
	float = true,
	size = { "60%", "60%" },
	center = true,
})

-- Workspace placement
hl.window_rule({
	match = { class = "^(spotify)$" },
	workspace = "special",
})
