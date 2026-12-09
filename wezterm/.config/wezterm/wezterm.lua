-- ============================================================
-- WEZTERM // MONOCHROME MEGASTRUCTURE
-- ============================================================

local wezterm = require("wezterm")
local config = wezterm.config_builder and wezterm.config_builder() or {}

-- ============================================================
-- PALETTE
-- ============================================================

local palette = {
	bg = "#090909",
	panel = "#111111",
	active = "#202020",
	hover = "#292929",
	border = "#444444",

	white = "#eeeeee",
	text = "#d0d0d0",
	gray = "#999999",
	muted = "#555555",
	black = "#090909",

	selection_bg = "#eeeeee",
	selection_fg = "#090909",
}

-- ============================================================
-- PERFORMANCE
-- ============================================================

config.max_fps = 240
config.animation_fps = 60

-- ============================================================
-- WINDOW
-- ============================================================

config.font_size = 14
config.window_decorations = "RESIZE"
config.enable_scroll_bar = false
config.window_close_confirmation = "NeverPrompt"

config.window_background_opacity = 1.0

config.text_background_opacity = 0.12

-- ============================================================
-- BACKGROUND IMAGE
-- ============================================================

config.window_background_image = "/home/lostfromlight/dotfiles/wezterm/.config/wezterm/bg.png"

config.window_background_image_hsb = {
	hue = 1.0,
	saturation = 1.0,
	brightness = 0.35,
}

config.window_background_opacity = 1.0
config.text_background_opacity = 0.12
-- ============================================================
-- COLORS
-- ============================================================

config.colors = {
	foreground = palette.text,
	background = palette.bg,

	cursor_bg = palette.white,
	cursor_fg = palette.black,
	cursor_border = palette.white,

	-- Bright selection
	selection_bg = palette.selection_bg,
	selection_fg = palette.selection_fg,

	-- ANSI
	ansi = {
		"#090909",
		"#777777",
		"#999999",
		"#aaaaaa",
		"#888888",
		"#999999",
		"#bbbbbb",
		"#d0d0d0",
	},

	-- Bright ANSI
	brights = {
		"#555555",
		"#999999",
		"#bbbbbb",
		"#cccccc",
		"#aaaaaa",
		"#bbbbbb",
		"#dddddd",
		"#eeeeee",
	},

	split = palette.border,

	-- Tab bar
	tab_bar = {
		background = palette.bg,

		active_tab = {
			bg_color = palette.active,
			fg_color = palette.white,
			intensity = "Bold",
		},

		inactive_tab = {
			bg_color = palette.panel,
			fg_color = palette.gray,
		},

		inactive_tab_hover = {
			bg_color = palette.hover,
			fg_color = palette.white,
		},

		new_tab = {
			bg_color = palette.bg,
			fg_color = palette.muted,
		},

		new_tab_hover = {
			bg_color = palette.active,
			fg_color = palette.white,
		},
	},
}

-- ============================================================
-- COPY LAST COMMAND + OUTPUT
-- ============================================================

local function copy_last_command(window, pane)
	local inputs = pane:get_semantic_zones("Input")
	local outputs = pane:get_semantic_zones("Output")

	if #inputs == 0 then
		window:toast_notification("WezTerm", "No command history found", nil, 2000)
		return
	end

	local command = pane:get_text_from_semantic_zone(inputs[#inputs])

	local output = ""

	if #outputs > 0 then
		output = pane:get_text_from_semantic_zone(outputs[#outputs])
	end

	window:copy_to_clipboard(command .. output, "Clipboard")

	window:toast_notification("WezTerm", "Last command + output copied", nil, 2000)
end

-- ============================================================
-- LEADER
-- ============================================================

config.leader = {
	key = "Space",
	mods = "CTRL",
	timeout_milliseconds = 2000,
}

-- ============================================================
-- KEYBINDINGS
-- ============================================================

config.keys = {
	-- Copy command + output
	{
		mods = "CTRL|SHIFT",
		key = "z",
		action = wezterm.action_callback(copy_last_command),
	},
	-- Rename workspace
	{
		key = "$",
		mods = "CTRL|SHIFT",
		action = wezterm.action.PromptInputLine({
			description = "Enter new workspace name",
			action = wezterm.action_callback(function(window, pane, line)
				if line then
					wezterm.mux.rename_workspace(wezterm.mux.get_active_workspace(), line)
				end
			end),
		}),
	},

	-- Rotate panes
	{
		mods = "LEADER",
		key = "r",
		action = wezterm.action.RotatePanes("Clockwise"),
	},

	-- Tabs
	{
		mods = "LEADER",
		key = "c",
		action = wezterm.action.SpawnTab("CurrentPaneDomain"),
	},
	{
		mods = "LEADER",
		key = "d",
		action = wezterm.action.CloseCurrentTab({ confirm = false }),
	},

	-- Panes
	{
		mods = "LEADER",
		key = "x",
		action = wezterm.action.CloseCurrentPane({ confirm = false }),
	},
	{
		mods = "LEADER",
		key = "\\",
		action = wezterm.action.SplitHorizontal({
			domain = "CurrentPaneDomain",
		}),
	},
	{
		mods = "LEADER",
		key = "-",
		action = wezterm.action.SplitVertical({
			domain = "CurrentPaneDomain",
		}),
	},

	-- Tab navigation
	{
		mods = "LEADER",
		key = "b",
		action = wezterm.action.ActivateTabRelative(-1),
	},
	{
		mods = "LEADER",
		key = "n",
		action = wezterm.action.ActivateTabRelative(1),
	},

	-- Pane navigation
	{
		mods = "LEADER",
		key = "h",
		action = wezterm.action.ActivatePaneDirection("Left"),
	},
	{
		mods = "LEADER",
		key = "j",
		action = wezterm.action.ActivatePaneDirection("Down"),
	},
	{
		mods = "LEADER",
		key = "k",
		action = wezterm.action.ActivatePaneDirection("Up"),
	},
	{
		mods = "LEADER",
		key = "l",
		action = wezterm.action.ActivatePaneDirection("Right"),
	},

	-- Resize panes
	{
		mods = "LEADER",
		key = "LeftArrow",
		action = wezterm.action.AdjustPaneSize({ "Left", 5 }),
	},
	{
		mods = "LEADER",
		key = "RightArrow",
		action = wezterm.action.AdjustPaneSize({ "Right", 5 }),
	},
	{
		mods = "LEADER",
		key = "DownArrow",
		action = wezterm.action.AdjustPaneSize({ "Down", 5 }),
	},
	{
		mods = "LEADER",
		key = "UpArrow",
		action = wezterm.action.AdjustPaneSize({ "Up", 5 }),
	},
}

-- Leader + 0-9 selects tabs
for i = 0, 9 do
	table.insert(config.keys, {
		key = tostring(i),
		mods = "LEADER",
		action = wezterm.action.ActivateTab(i),
	})
end

-- ============================================================
-- TAB BAR
-- ============================================================

config.hide_tab_bar_if_only_one_tab = false
config.tab_bar_at_bottom = true
config.use_fancy_tab_bar = false
config.tab_and_split_indices_are_zero_based = true
config.tab_max_width = 28

local function tab_title(tab)
	local title = tab_info.tab_title

	if title and #title > 0 then
		return title
	end

	title = tab_info.active_pane.title

	if title == "~" then
		return "SHELL"
	end

	return title ~= "" and title or "TERMINAL"
end

wezterm.on("format-tab-title", function(tab, tabs, panes, cfg, hover, max_width)
	local index = string.format("%02d", tab.tab_index)
	local title = tab_title(tab_info)

	local marker = tab.is_active and "◈" or "◇"

	title = wezterm.truncate_right(title, math.max(max_width - 10, 1))

	local bg = tab.is_active and palette.active or (hover and palette.hover or palette.panel)

	local fg = tab.is_active and palette.white or (hover and palette.white or palette.gray)

	local marker_color = tab.is_active and palette.white or palette.muted

	return {
		{ Background = { Color = bg } },

		{ Foreground = { Color = palette.border } },
		{ Text = "  " },

		{ Foreground = { Color = marker_color } },
		{ Text = marker .. " " },

		{ Foreground = { Color = fg } },
		{ Text = index .. "  " .. title },

		{ Foreground = { Color = palette.border } },
		{ Text = "  │  " },
	}
end)

-- ============================================================
-- STATUS HUD
-- ============================================================

wezterm.on("update-status", function(window, pane)
	-- LEFT: Leader indicator
	if window:leader_is_active() then
		window:set_left_status(wezterm.format({
			{ Background = { Color = palette.white } },
			{ Foreground = { Color = palette.black } },
			{ Attribute = { Intensity = "Bold" } },
			{ Text = " ◈09 " },

			{ Background = { Color = "#252525" } },
			{ Foreground = { Color = palette.white } },
			{ Text = " CMD " },

			{ Background = { Color = palette.white } },
			{ Foreground = { Color = palette.black } },
			{ Text = " ▰ " },

			{ Background = { Color = palette.bg } },
		}))
	else
		window:set_left_status("")
	end

	-- RIGHT: Git branch
	local user_vars = pane:get_user_vars()
	local branch = user_vars.git_branch or ""

	if branch ~= "" then
		window:set_right_status(wezterm.format({
			{ Background = { Color = palette.bg } },
			{ Foreground = { Color = palette.muted } },
			{ Text = " GIT " },

			{ Background = { Color = palette.active } },
			{ Foreground = { Color = palette.white } },
			{ Attribute = { Intensity = "Bold" } },
			{ Text = " 󰘬 " .. branch .. " " },

			{ Background = { Color = palette.bg } },
			{ Text = " " },
		}))
	else
		window:set_right_status("")
	end
end)

-- ============================================================
-- SESSION MANAGEMENT
-- ============================================================

local sessions = wezterm.plugin.require("https://github.com/abidibo/wezterm-sessions")

sessions.apply_to_config(config)

return config
