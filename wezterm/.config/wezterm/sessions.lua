local wezterm = require("wezterm")
local act = wezterm.action
local mux = wezterm.mux

local M = {}

local SESSION_DIR = wezterm.home_dir .. "/.local/share/wezterm-sessions"
local AUTOSAVE_SECONDS = 60
local last_autosave = 0

-- =========================================================
-- FILE HELPERS
-- =========================================================

local function ensure_dir()
	local ok = wezterm.run_child_process({
		"mkdir",
		"-p",
		SESSION_DIR,
	})
	return ok
end

local function encode_name(name)
	return (name:gsub("[^%w%-_]", function(ch)
		return string.format("%%%02X", string.byte(ch))
	end))
end

local function decode_name(name)
	return (name:gsub("%%(%x%x)", function(hex)
		return string.char(tonumber(hex, 16))
	end))
end

local function session_path(name)
	return SESSION_DIR .. "/" .. encode_name(name) .. ".json"
end

local function write_json(path, value)
	if not ensure_dir() then
		wezterm.log_error("sessions: cannot create session directory")
		return false
	end

	local ok, encoded = pcall(wezterm.json_encode, value)
	if not ok then
		wezterm.log_error("sessions: JSON encode failed: " .. tostring(encoded))
		return false
	end

	local file, err = io.open(path, "w")
	if not file then
		wezterm.log_error("sessions: write failed: " .. tostring(err))
		return false
	end

	file:write(encoded, "\n")
	file:close()

	return true
end

local function read_json(path)
	local file = io.open(path, "r")
	if not file then
		return nil
	end

	local raw = file:read("*a")
	file:close()

	local ok, value = pcall(wezterm.json_parse, raw)
	if not ok then
		wezterm.log_error("sessions: JSON parse failed: " .. tostring(value))
		return nil
	end

	return value
end

local function get_cwd(pane)
	local url = pane:get_current_working_dir()

	if not url then
		return wezterm.home_dir
	end

	if type(url) == "table" and url.file_path then
		return url.file_path
	end

	local value = tostring(url)
	value = value:gsub("^file://localhost", "")
	value = value:gsub("^file://", "")

	return value ~= "" and value or wezterm.home_dir
end

-- =========================================================
-- LAYOUT CAPTURE
-- =========================================================

local function rect_bounds(panes)
	local bounds = {
		left = math.huge,
		top = math.huge,
		right = -math.huge,
		bottom = -math.huge,
	}

	for _, p in ipairs(panes) do
		bounds.left = math.min(bounds.left, p.left)
		bounds.top = math.min(bounds.top, p.top)
		bounds.right = math.max(bounds.right, p.left + p.width)
		bounds.bottom = math.max(bounds.bottom, p.top + p.height)
	end

	return bounds
end

local function make_tree(panes)
	if #panes == 1 then
		return { leaf = panes[1] }
	end

	local bounds = rect_bounds(panes)
	local best = nil

	local function consider(axis, cut)
		local first, second = {}, {}

		for _, p in ipairs(panes) do
			if axis == "x" then
				local edge = p.left + p.width

				if edge <= cut then
					first[#first + 1] = p
				elseif p.left >= cut then
					second[#second + 1] = p
				else
					return
				end
			else
				local edge = p.top + p.height

				if edge <= cut then
					first[#first + 1] = p
				elseif p.top >= cut then
					second[#second + 1] = p
				else
					return
				end
			end
		end

		if #first == 0 or #second == 0 then
			return
		end

		local total
		local first_bounds = rect_bounds(first)

		if axis == "x" then
			total = bounds.right - bounds.left
		else
			total = bounds.bottom - bounds.top
		end

		local first_size

		if axis == "x" then
			first_size = first_bounds.right - bounds.left
		else
			first_size = first_bounds.bottom - bounds.top
		end

		local ratio = total > 0 and first_size / total or 0.5
		local score = math.abs(ratio - 0.5)

		if not best or score < best.score then
			best = {
				axis = axis,
				cut = cut,
				first = first,
				second = second,
				score = score,
			}
		end
	end

	local xs, ys = {}, {}

	for _, p in ipairs(panes) do
		xs[p.left] = true
		xs[p.left + p.width] = true
		ys[p.top] = true
		ys[p.top + p.height] = true
	end

	for x in pairs(xs) do
		if x > bounds.left and x < bounds.right then
			consider("x", x)
		end
	end

	for y in pairs(ys) do
		if y > bounds.top and y < bounds.bottom then
			consider("y", y)
		end
	end

	if not best then
		table.sort(panes, function(a, b)
			if a.left == b.left then
				return a.top < b.top
			end
			return a.left < b.left
		end)

		local node = { leaf = panes[1] }

		for i = 2, #panes do
			node = {
				axis = "x",
				first = node,
				second = { leaf = panes[i] },
				ratio = 1 / i,
			}
		end

		return node
	end

	local second_bounds = rect_bounds(best.second)

	local total
	local second_size

	if best.axis == "x" then
		total = bounds.right - bounds.left
		second_size = second_bounds.right - best.cut
	else
		total = bounds.bottom - bounds.top
		second_size = second_bounds.bottom - best.cut
	end

	local ratio = total > 0 and second_size / total or 0.5

	return {
		axis = best.axis,
		first = make_tree(best.first),
		second = make_tree(best.second),
		ratio = math.max(0.05, math.min(0.95, ratio)),
	}
end

local function first_leaf(node)
	if node.leaf then
		return node.leaf
	end

	return first_leaf(node.first)
end

local function capture_tab(tab, info)
	local pane_info = tab:panes_with_info()
	local panes = {}

	for _, pinfo in ipairs(pane_info) do
		local pane = pinfo.pane

		panes[#panes + 1] = {
			left = pinfo.left,
			top = pinfo.top,
			width = pinfo.width,
			height = pinfo.height,

			cwd = get_cwd(pane),
			title = pane:get_title(),
			foreground = pane:get_foreground_process_name(),

			active = pinfo.is_active,
			zoomed = pinfo.is_zoomed,
		}
	end

	local size = tab:get_size()

	return {
		title = tab:get_title(),
		active = info and info.is_active or false,

		panes = panes,
		tree = make_tree(panes),

		cols = size and size.cols or 120,
		rows = size and size.rows or 32,
	}
end

local function capture_workspace(workspace, name)
	local snapshot = {
		version = 2,
		name = name,
		source_workspace = workspace,
		saved_at = os.date("%Y-%m-%d %H:%M:%S"),
		windows = {},
	}

	for _, window in ipairs(mux.all_windows()) do
		if window:get_workspace() == workspace then
			local win = {
				title = window:get_title(),
				tabs = {},
			}

			for _, info in ipairs(window:tabs_with_info()) do
				win.tabs[#win.tabs + 1] = capture_tab(info.tab, info)
			end

			if #win.tabs > 0 then
				snapshot.windows[#snapshot.windows + 1] = win
			end
		end
	end

	return snapshot
end

-- =========================================================
-- SAVE SESSION
-- =========================================================

local function save_session(name, workspace)
	name = name and name:gsub("^%s+", ""):gsub("%s+$", "")

	if not name or name == "" then
		return false
	end

	workspace = workspace or mux.get_active_workspace()

	local snapshot = capture_workspace(workspace, name)

	if #snapshot.windows == 0 then
		wezterm.log_error("sessions: no windows found in " .. workspace)
		return false
	end

	return write_json(session_path(name), snapshot)
end

-- =========================================================
-- SESSION LIST
-- =========================================================

local function list_sessions()
	ensure_dir()

	local choices = {}

	for _, path in ipairs(wezterm.glob(SESSION_DIR .. "/*.json") or {}) do
		local filename = path:match("([^/]+)%.json$")

		if filename then
			local data = read_json(path)
			local name = data and data.name or decode_name(filename)

			choices[#choices + 1] = {
				id = name,
				label = name,
			}
		end
	end

	table.sort(choices, function(a, b)
		return a.label:lower() < b.label:lower()
	end)

	return choices
end

-- =========================================================
-- LAYOUT RESTORATION
-- =========================================================

local function restore_tree(pane, node)
	if not node then
		return
	end

	if node.leaf then
		return pane
	end

	if not node.first or not node.second then
		error("Invalid saved pane tree")
	end

	local second_leaf = first_leaf(node.second)

	local direction = node.axis == "y" and "Bottom" or "Right"

	-- Create the second branch of the saved split.
	local new_pane = pane:split({
		direction = direction,
		size = node.ratio or 0.5,
		cwd = second_leaf.cwd or wezterm.home_dir,
	})

	if not new_pane then
		error("Failed to create pane split")
	end

	-- Rebuild both branches recursively.
	restore_tree(pane, node.first)
	restore_tree(new_pane, node.second)

	return pane
end

local function restore_tab(window, saved_tab, initial_tab, initial_pane)
	local first = first_leaf(saved_tab.tree)

	local tab, pane

	if initial_tab and initial_pane then
		tab = initial_tab
		pane = initial_pane
	else
		-- Each additional saved tab gets its own initial pane.
		tab, pane = window:spawn_tab({
			cwd = first.cwd or wezterm.home_dir,
		})
	end

	if not tab or not pane then
		error("Could not create saved tab")
	end

	-- Always rebuild the saved layout.
	if saved_tab.tree and not saved_tab.tree.leaf then
		restore_tree(pane, saved_tab.tree)
	end

	if saved_tab.title and saved_tab.title ~= "" then
		tab:set_title(saved_tab.title)
	end

	-- Restore the active pane using saved geometry.
	for _, p in ipairs(saved_tab.panes or {}) do
		if p.active then
			local best
			local best_score

			for _, candidate in ipairs(tab:panes_with_info()) do
				local score = math.abs(candidate.left - p.left)
					+ math.abs(candidate.top - p.top)
					+ math.abs(candidate.width - p.width)
					+ math.abs(candidate.height - p.height)

				if not best_score or score < best_score then
					best = candidate.pane
					best_score = score
				end
			end

			if best then
				best:activate()
			end

			break
		end
	end

	-- Restore zoom state.
	for _, p in ipairs(saved_tab.panes or {}) do
		if p.zoomed then
			tab:set_zoomed(true)
			break
		end
	end

	return tab
end

-- =========================================================
-- RESTORE SESSION
-- =========================================================

local function restore_session(name)
	local path = session_path(name)
	local snapshot = read_json(path)

	if not snapshot or not snapshot.windows or #snapshot.windows == 0 then
		error("Session is missing or empty: " .. name)
	end

	local first_window = nil
	local restored_window_count = 0

	-- IMPORTANT:
	-- Never just switch to an existing workspace.
	-- Always spawn fresh windows and rebuild the saved layout.
	for _, saved_window in ipairs(snapshot.windows) do
		if saved_window.tabs and #saved_window.tabs > 0 then
			local first_tab = saved_window.tabs[1]
			local first_pane = first_leaf(first_tab.tree)

			local tab, pane, window = mux.spawn_window({
				workspace = { name },
				cwd = first_pane.cwd or wezterm.home_dir,
				width = first_tab.cols or 120,
				height = first_tab.rows or 32,
			})

			if not tab or not pane or not window then
				error("Could not create window for session: " .. name)
			end

			first_window = first_window or window

			if saved_window.title and saved_window.title ~= "" then
				window:set_title(saved_window.title)
			end

			local restored_tabs = {}

			-- Restore the first tab using the actual objects
			-- returned by mux.spawn_window.
			restored_tabs[1] = restore_tab(window, first_tab, tab, pane)

			-- Restore remaining tabs.
			for i = 2, #saved_window.tabs do
				restored_tabs[i] = restore_tab(window, saved_window.tabs[i])
			end

			-- Restore previously active tab.
			for i, saved in ipairs(saved_window.tabs) do
				if saved.active and restored_tabs[i] then
					restored_tabs[i]:activate()
					break
				end
			end

			restored_window_count = restored_window_count + 1
		end
	end

	if not first_window then
		error("No windows could be restored")
	end

	-- Activate the restored workspace and focus its first window.
	mux.set_active_workspace(name)

	local gui_window = first_window:gui_window()

	if gui_window then
		gui_window:focus()
	end

	return restored_window_count
end

-- =========================================================
-- SAVE KEYBIND
-- =========================================================

local function save_action()
	return act.PromptInputLine({
		description = "Save session — enter a name",

		action = wezterm.action_callback(function(window, pane, line)
			if not line then
				return
			end

			local name = line:gsub("^%s+", ""):gsub("%s+$", "")

			if name == "" then
				return
			end

			local workspace = mux.get_active_workspace()
			local ok = save_session(name, workspace)

			if ok then
				window:toast_notification("Sessions", "Saved session: " .. name, nil, 3000)
			else
				window:toast_notification("Sessions", "Could not save session: " .. name, nil, 4000)
			end
		end),
	})
end

-- =========================================================
-- LOAD KEYBIND
-- =========================================================

local function load_action()
	return wezterm.action_callback(function(window, pane)
		local choices = list_sessions()

		if #choices == 0 then
			window:toast_notification("Sessions", "No saved sessions found", nil, 3000)
			return
		end

		window:perform_action(
			act.InputSelector({
				title = "Load saved session",
				fuzzy = true,
				choices = choices,

				action = wezterm.action_callback(function(w, p, id)
					if not id then
						return
					end

					-- Catch errors so the failure is visible.
					local ok, result = pcall(restore_session, id)

					if ok then
						w:toast_notification("Sessions", "Restored " .. id .. " (" .. result .. " windows)", nil, 3500)
					else
						wezterm.log_error("sessions: restoration failed: " .. tostring(result))

						w:toast_notification("Sessions", "Load failed: " .. tostring(result), nil, 6000)
					end
				end),
			}),
			pane
		)
	end)
end

-- =========================================================
-- DELETE KEYBIND
-- =========================================================

local function delete_action()
	return wezterm.action_callback(function(window, pane)
		local choices = list_sessions()

		if #choices == 0 then
			window:toast_notification("Sessions", "No saved sessions to delete", nil, 3000)
			return
		end

		window:perform_action(
			act.InputSelector({
				title = "Delete saved session",
				fuzzy = true,
				choices = choices,

				action = wezterm.action_callback(function(w, p, id)
					if not id then
						return
					end

					local ok, err = os.remove(session_path(id))

					if ok then
						w:toast_notification("Sessions", "Deleted session: " .. id, nil, 3000)
					else
						wezterm.log_error("sessions: delete failed: " .. tostring(err))

						w:toast_notification("Sessions", "Could not delete session", nil, 4000)
					end
				end),
			}),
			pane
		)
	end)
end

-- =========================================================
-- SETUP
-- =========================================================

function M.setup(config, options)
	options = options or {}

	local autosave_seconds = options.autosave_seconds

	if autosave_seconds == nil then
		autosave_seconds = AUTOSAVE_SECONDS
	end

	config.keys = config.keys or {}

	-- CTRL + SHIFT + S: Save session.
	table.insert(config.keys, {
		key = "S",
		mods = "CTRL|SHIFT",
		action = save_action(),
	})

	-- CTRL + SHIFT + L: Load session.
	table.insert(config.keys, {
		key = "F9",
		mods = "NONE",
		action = load_action(),
	})

	-- CTRL + SHIFT + X: Delete saved session.
	table.insert(config.keys, {
		key = "X",
		mods = "CTRL|SHIFT",
		action = delete_action(),
	})

	-- CTRL + SHIFT + N: Rename current workspace.
	table.insert(config.keys, {
		key = "N",
		mods = "CTRL|SHIFT",

		action = wezterm.action_callback(function(window, pane)
			local current = mux.get_active_workspace()

			window:perform_action(
				act.PromptInputLine({
					description = "Rename current workspace",
					initial_value = current,

					action = wezterm.action_callback(function(w, p, line)
						if line and line:gsub("%s+", "") ~= "" then
							mux.rename_workspace(current, line)
						end
					end),
				}),
				pane
			)
		end),
	})

	-- Periodic autosave.
	if autosave_seconds and autosave_seconds > 0 then
		wezterm.on("update-status", function(window, pane)
			local now = os.time()

			if now - last_autosave < autosave_seconds then
				return
			end

			last_autosave = now

			for _, workspace in ipairs(mux.get_workspace_names()) do
				local ok, err = pcall(save_session, workspace, workspace)

				if not ok then
					wezterm.log_error("sessions: autosave error: " .. tostring(err))
				end
			end
		end)
	end
end

return M
