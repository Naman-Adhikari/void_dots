-- ~/.config/awesome/widgets/bluetooth.lua
--
-- Compact monochrome Bluetooth widget for AwesomeWM.
-- Backend: BlueZ / bluetoothctl
-- UI: Custom Wibox popup anchored to the clicked bar widget.
--
-- Left click: Toggle popup
-- Right click: Toggle Bluetooth power
--
-- Dependencies: awesome, bluez, bluetoothctl, notify-send

local awful = require("awful")
local gears = require("gears")
local wibox = require("wibox")

local M = {}

---------------------------------------------------------------------------
-- CONFIGURATION
---------------------------------------------------------------------------

local defaults = {
	font = "JetBrainsMono Nerd Font 11",
	menu_font = "JetBrainsMono Nerd Font 9",

	bg = "#111111",
	surface = "#191919",
	surface_hover = "#292929",
	border = "#303030",

	fg = "#eeeeee",
	muted = "#858585",
	dim = "#606060",

	width = 270,
	row_height = 29,
	border_width = 1,
	scan_duration = 8,
}

local function merge_options(opts)
	local result = {}

	for key, value in pairs(defaults) do
		result[key] = value
	end

	for key, value in pairs(opts or {}) do
		result[key] = value
	end

	return result
end

---------------------------------------------------------------------------
-- HELPERS
---------------------------------------------------------------------------

local function escape_markup(value)
	return tostring(value or "")
		:gsub("&", "&amp;")
		:gsub("<", "&lt;")
		:gsub(">", "&gt;")
		:gsub('"', "&quot;")
		:gsub("'", "&apos;")
end

local function run(args, callback)
	awful.spawn.easy_async(args, function(stdout, stderr, reason, exit_code)
		if callback then
			callback(stdout or "", stderr or "", reason, exit_code or 1)
		end
	end)
end

local function notify(title, message)
	awful.spawn.easy_async({
		"notify-send",
		"-a",
		"Bluetooth",
		title,
		message,
	})
end

local function parse_yes(output, key)
	return output:match(key .. ":%s*(%a+)") == "yes"
end

local function valid_mac(mac)
	return type(mac) == "string" and mac:match("^%x%x:%x%x:%x%x:%x%x:%x%x:%x%x$") ~= nil
end

---------------------------------------------------------------------------
-- DEVICE DISCOVERY
---------------------------------------------------------------------------

local function get_devices(callback)
	run({ "bluetoothctl", "devices" }, function(stdout, _, _, code)
		local devices = {}

		if code ~= 0 then
			callback(devices)
			return
		end

		for line in stdout:gmatch("[^\r\n]+") do
			local mac, name = line:match("^Device%s+(%x%x:%x%x:%x%x:%x%x:%x%x:%x%x)%s+(.+)$")

			if mac and valid_mac(mac) then
				devices[#devices + 1] = {
					mac = mac,
					name = name,
					paired = false,
					trusted = false,
					connected = false,
				}
			end
		end

		if #devices == 0 then
			callback(devices)
			return
		end

		local remaining = #devices

		for _, device in ipairs(devices) do
			local current = device

			run({ "bluetoothctl", "info", current.mac }, function(info)
				current.paired = parse_yes(info, "Paired")
				current.trusted = parse_yes(info, "Trusted")
				current.connected = parse_yes(info, "Connected")

				remaining = remaining - 1

				if remaining == 0 then
					table.sort(devices, function(a, b)
						if a.connected ~= b.connected then
							return a.connected
						end

						if a.paired ~= b.paired then
							return a.paired
						end

						return a.name:lower() < b.name:lower()
					end)

					callback(devices)
				end
			end)
		end
	end)
end

---------------------------------------------------------------------------
-- WIDGET
---------------------------------------------------------------------------

function M.create(opts)
	local cfg = merge_options(opts)

	local powered = false
	local scanning = false
	local popup = nil

	-- Geometry of the actual bar widget that was clicked.
	local anchor_geometry = nil
	local anchor_screen = nil

	-- Prevent concurrent popup refreshes.
	local refresh_pending = false
	local refresh_again = false

	-----------------------------------------------------------------------
	-- BAR ICON
	-----------------------------------------------------------------------

	local icon = wibox.widget.textbox()
	icon.text = "󰂲"
	icon.font = cfg.font
	icon.align = "center"
	icon.valign = "center"
	icon.forced_width = 25

	local function update_icon()
		run({ "bluetoothctl", "show" }, function(stdout, _, _, code)
			powered = code == 0 and parse_yes(stdout, "Powered")
			icon.text = powered and "󰂯" or "󰂲"
		end)
	end

	-----------------------------------------------------------------------
	-- TEXT AND LAYOUT HELPERS
	-----------------------------------------------------------------------

	local function text_widget(value, color, font)
		local widget = wibox.widget.textbox()
		widget.font = font or cfg.menu_font
		widget.align = "left"
		widget.valign = "center"

		widget:set_markup('<span foreground="' .. color .. '">' .. escape_markup(value) .. "</span>")

		return widget
	end

	local function margin(widget, left, right, top, bottom)
		return wibox.container.margin(widget, left or 0, right or 0, top or 0, bottom or 0)
	end

	local function separator()
		local line = wibox.widget.separator({
			orientation = "horizontal",
			forced_height = 1,
			color = cfg.border,
		})

		return margin(line, 0, 0, 5, 5)
	end

	local function section(label)
		return margin(text_widget(label, cfg.dim), 4, 4, 7, 4)
	end

	-----------------------------------------------------------------------
	-- INTERACTIVE ROW
	-----------------------------------------------------------------------

	local function make_row(label, callback, color)
		local content = text_widget(label, color or cfg.fg)

		local background =
			wibox.container.background(margin(content, 9, 9, 5, 5), cfg.surface, gears.shape.rounded_rect)

		background.forced_height = cfg.row_height

		background:connect_signal("mouse::enter", function()
			background.bg = cfg.surface_hover
		end)

		background:connect_signal("mouse::leave", function()
			background.bg = cfg.surface
		end)

		if callback then
			background:buttons(gears.table.join(awful.button({}, 1, callback)))
		end

		return margin(background, 0, 0, 1, 1)
	end

	-----------------------------------------------------------------------
	-- DEVICE ROW
	-----------------------------------------------------------------------

	local function make_device_row(device, callback)
		local status
		local symbol
		local status_color

		if device.connected then
			status = "CONNECTED"
			symbol = "󰂯"
			status_color = cfg.fg
		elseif device.paired then
			status = "PAIRED"
			symbol = "󰂱"
			status_color = cfg.muted
		else
			status = "AVAILABLE"
			symbol = "󰂲"
			status_color = cfg.dim
		end

		local layout = wibox.layout.align.horizontal()
		local left = wibox.layout.fixed.horizontal()

		left:add(text_widget(symbol, cfg.fg))
		left:add(margin(text_widget(device.name, cfg.fg), 7, 0, 0, 0))

		layout:set_left(left)
		layout:set_right(text_widget(status, status_color))

		local background = wibox.container.background(margin(layout, 9, 9, 5, 5), cfg.surface, gears.shape.rounded_rect)

		background.forced_height = cfg.row_height + 2

		background:connect_signal("mouse::enter", function()
			background.bg = cfg.surface_hover
		end)

		background:connect_signal("mouse::leave", function()
			background.bg = cfg.surface
		end)

		background:buttons(gears.table.join(awful.button({}, 1, callback)))

		return margin(background, 0, 0, 1, 1)
	end

	-----------------------------------------------------------------------
	-- POPUP POSITIONING
	-----------------------------------------------------------------------

	local function position_popup()
		if not popup or not anchor_geometry then
			return
		end

		local wa = anchor_screen.workarea

		local x = anchor_geometry.x
		local y = anchor_geometry.y + 8

		-- Keep popup inside horizontal boundaries
		x = math.max(wa.x, math.min(x, wa.x + wa.width - popup.width))

		-- Open above the cursor if there isn't enough room below
		if y + popup.height > wa.y + wa.height then
			y = anchor_geometry.y - popup.height - 8
		end

		popup.x = x
		popup.y = y
	end

	--------------------------------------------------------
	-- POPUP CONTENT
	-----------------------------------------------------------------------

	local refresh_popup

	local function build_popup(is_powered, devices)
		local layout = wibox.layout.fixed.vertical()

		-------------------------------------------------------------------
		-- HEADER
		-------------------------------------------------------------------

		local header = wibox.layout.align.horizontal()
		local heading = wibox.layout.fixed.horizontal()

		heading:add(text_widget("󰂯", cfg.fg))
		heading:add(margin(text_widget("BLUETOOTH", cfg.fg, cfg.menu_font .. " Bold"), 7, 0, 0, 0))

		header:set_left(heading)
		header:set_right(text_widget(is_powered and "●  ON" or "●  OFF", is_powered and cfg.fg or cfg.dim))

		layout:add(margin(header, 4, 4, 4, 7))
		layout:add(separator())

		-------------------------------------------------------------------
		-- CONTROLS
		-------------------------------------------------------------------

		layout:add(section("CONTROLS"))

		layout:add(make_row(is_powered and "󰐥   Turn Bluetooth off" or "󰐥   Turn Bluetooth on", function()
			local target = not is_powered

			run({
				"bluetoothctl",
				"power",
				target and "on" or "off",
			}, function(_, _, _, code)
				if code == 0 then
					notify("Bluetooth", target and "Bluetooth enabled" or "Bluetooth disabled")
				else
					notify("Bluetooth", "Power operation failed")
				end

				update_icon()
				refresh_popup()
			end)
		end))

		layout:add(make_row(scanning and "󰑓   Scanning..." or "󰖟   Scan for devices", function()
			if scanning then
				return
			end

			scanning = true
			refresh_popup()
			notify("Bluetooth", "Scanning for nearby devices...")

			run({
				"bluetoothctl",
				"--timeout",
				tostring(cfg.scan_duration),
				"scan",
				"on",
			}, function()
				scanning = false
				notify("Bluetooth", "Device scan finished")
				update_icon()
				refresh_popup()
			end)
		end))

		layout:add(make_row("󰑐   Refresh device list", function()
			refresh_popup()
		end, cfg.muted))

		-------------------------------------------------------------------
		-- DEVICES
		-------------------------------------------------------------------

		layout:add(separator())
		layout:add(section("DEVICES"))

		if not is_powered then
			layout:add(make_row("Bluetooth is turned off", nil, cfg.dim))
		elseif #devices == 0 then
			layout:add(make_row("No devices found", nil, cfg.dim))
			layout:add(make_row("Use Scan to discover devices", nil, cfg.dim))
		else
			for _, device in ipairs(devices) do
				local d = device

				layout:add(make_device_row(d, function()
					if d.connected then
						run({
							"bluetoothctl",
							"disconnect",
							d.mac,
						}, function(_, _, _, code)
							notify("Bluetooth", code == 0 and ("Disconnected " .. d.name) or "Disconnect failed")
							update_icon()
							refresh_popup()
						end)
					elseif d.paired then
						run({
							"bluetoothctl",
							"connect",
							d.mac,
						}, function(_, _, _, code)
							notify("Bluetooth", code == 0 and ("Connected to " .. d.name) or "Connection failed")
							update_icon()
							refresh_popup()
						end)
					else
						run({
							"bluetoothctl",
							"--agent",
							"NoInputNoOutput",
							"pair",
							d.mac,
						}, function(_, _, _, code)
							if code ~= 0 then
								notify("Bluetooth", "Pairing failed: " .. d.name)
								refresh_popup()
								return
							end

							run({
								"bluetoothctl",
								"trust",
								d.mac,
							}, function()
								run({
									"bluetoothctl",
									"connect",
									d.mac,
								}, function()
									notify("Bluetooth", "Pairing sequence completed: " .. d.name)
									update_icon()
									refresh_popup()
								end)
							end)
						end)
					end
				end))

				if d.paired then
					layout:add(
						make_row("   " .. (d.trusted and "󰌾   Untrust device" or "󰌿   Trust device"), function()
							run({
								"bluetoothctl",
								d.trusted and "untrust" or "trust",
								d.mac,
							}, function(_, _, _, code)
								notify("Bluetooth", code == 0 and "Trust setting updated" or "Trust operation failed")
								refresh_popup()
							end)
						end, cfg.muted)
					)

					layout:add(make_row("   󰆴   Forget device", function()
						run({
							"bluetoothctl",
							"remove",
							d.mac,
						}, function(_, _, _, code)
							notify("Bluetooth", code == 0 and ("Forgot " .. d.name) or "Could not remove device")
							update_icon()
							refresh_popup()
						end)
					end, cfg.muted))
				end
			end
		end

		-------------------------------------------------------------------
		-- FOOTER
		-------------------------------------------------------------------

		layout:add(separator())

		local footer = wibox.layout.align.horizontal()
		footer:set_left(text_widget("BlueZ", cfg.dim))
		footer:set_right(text_widget(scanning and "SCANNING" or "BLUETOOTH", cfg.dim))

		layout:add(margin(footer, 4, 4, 2, 2))

		-------------------------------------------------------------------
		-- POPUP
		-------------------------------------------------------------------

		local content = margin(layout, 8, 8, 6, 6)
		content.forced_width = cfg.width

		if not popup then
			popup = awful.popup({
				screen = anchor_screen or awful.screen.focused(),
				ontop = true,
				visible = false,
				bg = cfg.bg,
				fg = cfg.fg,
				border_width = cfg.border_width,
				border_color = cfg.border,
				shape = gears.shape.rounded_rect,
				widget = content,
			})
		else
			popup.widget = content
			popup.screen = anchor_screen or awful.screen.focused()
		end

		popup.visible = true

		-- Let Wibox calculate the new popup dimensions before placing it.
		-- The placement function uses the saved bar-widget geometry.
		position_popup()
	end

	-----------------------------------------------------------------------
	-- REFRESH
	-----------------------------------------------------------------------

	refresh_popup = function()
		if refresh_pending then
			refresh_again = true
			return
		end

		refresh_pending = true

		run({ "bluetoothctl", "show" }, function(stdout, _, _, code)
			local is_powered = code == 0 and parse_yes(stdout, "Powered")

			powered = is_powered
			update_icon()

			get_devices(function(devices)
				refresh_pending = false
				build_popup(is_powered, devices)

				if refresh_again then
					refresh_again = false
					refresh_popup()
				end
			end)
		end)
	end

	-----------------------------------------------------------------------
	-- CAPTURE THE CLICKED WIDGET GEOMETRY
	-----------------------------------------------------------------------

	local function capture_anchor()
		local coords = mouse.coords()

		anchor_geometry = {
			x = coords.x,
			y = coords.y,
			width = 1,
			height = 1,
		}

		anchor_screen = mouse.screen or awful.screen.focused()
	end

	-----------------------------------------------------------------------
	-- MOUSE BINDINGS
	-----------------------------------------------------------------------

	icon:buttons(gears.table.join(
		awful.button({}, 1, function()
			if popup and popup.visible then
				popup.visible = false
				return
			end

			capture_anchor()
			refresh_popup()
		end),

		awful.button({}, 3, function()
			run({ "bluetoothctl", "show" }, function(stdout)
				local on = parse_yes(stdout, "Powered")

				run({
					"bluetoothctl",
					"power",
					on and "off" or "on",
				}, function(_, _, _, code)
					if code ~= 0 then
						notify("Bluetooth", "Could not change power state")
					end

					update_icon()

					if popup and popup.visible then
						refresh_popup()
					end
				end)
			end)
		end)
	))

	-----------------------------------------------------------------------
	-- INITIALIZATION
	-----------------------------------------------------------------------

	update_icon()

	return icon
end

return M
