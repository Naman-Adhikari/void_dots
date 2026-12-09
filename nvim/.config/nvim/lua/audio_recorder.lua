local M = {}

local uv = vim.uv or vim.loop

local state = {
	job = nil,
	pid = nil,
	filepath = nil,
	recording_dir = nil,
	segments_dir = nil,
	output_file = nil,
	stopping = false,
	processing = false,
	player = nil,
}

local TRIM_DURATION = 0.5

-- --------------------------------------------------
-- Utilities
-- --------------------------------------------------

local function notify(message, level)
	vim.notify("[Audio] " .. message, level or vim.log.levels.INFO)
end

local function exists(cmd)
	return vim.fn.executable(cmd) == 1
end

local function mkdir(path)
	vim.fn.mkdir(path, "p")
end

local function get_project()
	local script = vim.api.nvim_buf_get_name(0)

	if script == "" then
		notify("Save your Markdown script before recording.", vim.log.levels.ERROR)
		return
	end

	local directory = vim.fn.fnamemodify(script, ":h")
	local name = vim.fn.fnamemodify(script, ":t:r")

	local recording = directory .. "/Recording"

	return {
		recording = recording,
		segments = recording .. "/segments",
		output = recording .. "/" .. name .. ".wav",
	}
end

local function next_segment(directory)
	local files = vim.fn.globpath(directory, "*.wav", false, true)
	local highest = 0

	for _, file in ipairs(files) do
		local number = tonumber(vim.fn.fnamemodify(file, ":t"):match("^(%d+)%.wav$"))

		if number and number > highest then
			highest = number
		end
	end

	return string.format("%03d.wav", highest + 1)
end

-- --------------------------------------------------
-- Audio trimming
-- --------------------------------------------------

local function trim_segment(filepath, callback)
	if not exists("ffmpeg") or not exists("ffprobe") then
		callback(false, "FFmpeg/FFprobe not found. Original preserved.")
		return
	end

	local temp = filepath .. ".trim.wav"

	vim.fn.delete(temp)

	-- Determine the recording duration first.

	local duration

	vim.fn.jobstart({
		"ffprobe",
		"-v",
		"error",
		"-show_entries",
		"format=duration",
		"-of",
		"default=noprint_wrappers=1:nokey=1",
		filepath,
	}, {
		stdout_buffered = true,

		on_stdout = function(_, data)
			duration = tonumber(table.concat(data or {}, "\n"):match("[%d%.]+"))
		end,

		on_exit = function(_, code)
			vim.schedule(function()
				if code ~= 0 or not duration then
					callback(false, "Could not determine audio duration.")
					return
				end

				-- Protect recordings that are too short.
				-- Both ends require a total of 1 second.

				if duration <= (TRIM_DURATION * 2) then
					callback(true, "Recording too short to trim; kept original.")
					return
				end

				-- Remove the first 0.5 seconds,
				-- then reverse and remove the original last 0.5 seconds.

				vim.fn.jobstart({
					"ffmpeg",
					"-y",
					"-loglevel",
					"error",
					"-i",
					filepath,
					"-af",
					"atrim=start=0.8,areverse,atrim=start=0.5,areverse",
					"-c:a",
					"pcm_s16le",
					temp,
				}, {
					on_exit = function(_, trim_code)
						vim.schedule(function()
							if trim_code == 0 and vim.fn.getfsize(temp) > 44 then
								local result = vim.fn.rename(temp, filepath)

								if result == 0 then
									callback(true, "Trimmed first and last 0.5 seconds.")
								else
									vim.fn.delete(temp)
									callback(false, "Could not replace original recording.")
								end
							else
								vim.fn.delete(temp)
								callback(false, "Trimming failed. Original preserved.")
							end
						end)
					end,
				})
			end)
		end,
	})
end

-- --------------------------------------------------
-- Recording
-- --------------------------------------------------

function M.start()
	if state.job or state.processing then
		notify("A recording or processing operation is already running.", vim.log.levels.WARN)
		return
	end

	if not exists("pw-record") then
		notify("pw-record was not found. Install PipeWire.", vim.log.levels.ERROR)
		return
	end

	local project = get_project()

	if not project then
		return
	end

	mkdir(project.segments)

	local filename = next_segment(project.segments)
	local filepath = project.segments .. "/" .. filename

	state.filepath = filepath
	state.recording_dir = project.recording
	state.segments_dir = project.segments
	state.output_file = project.output
	state.stopping = false

	local job = vim.fn.jobstart({
		"pw-record",
		"--format",
		"s16",
		"--rate",
		"48000",
		"--channels",
		"1",
		filepath,
	}, {
		on_exit = function(_, code)
			vim.schedule(function()
				if state.filepath ~= filepath then
					return
				end

				state.job = nil
				state.pid = nil

				-- Check that a usable WAV was created.

				if vim.fn.getfsize(filepath) <= 44 then
					state.filepath = nil
					state.stopping = false

					notify("Recording failed or produced an empty file. Exit code: " .. code, vim.log.levels.ERROR)
					return
				end

				-- Keep the recorder busy until trimming finishes.

				state.processing = true

				trim_segment(filepath, function(success, message)
					state.processing = false
					state.stopping = false
					state.filepath = nil

					if success then
						notify("Saved " .. filename .. " | " .. message)
					else
						notify("Saved " .. filename .. " | " .. message, vim.log.levels.WARN)
					end
				end)
			end)
		end,
	})

	if job <= 0 then
		state.filepath = nil
		notify("Could not start pw-record.", vim.log.levels.ERROR)
		return
	end

	state.job = job
	state.pid = vim.fn.jobpid(job)

	notify("Recording " .. filename)
end

-- --------------------------------------------------
-- Stop recording
-- --------------------------------------------------

function M.stop()
	if not state.job then
		notify("No recording is running.", vim.log.levels.WARN)
		return
	end

	if state.stopping then
		return
	end

	state.stopping = true

	-- SIGINT allows pw-record to finalize its WAV file.

	local ok, result = pcall(uv.kill, state.pid, 2)

	if not ok or result == nil or result == false then
		state.stopping = false
		notify("Could not stop recording.", vim.log.levels.ERROR)
		return
	end

	notify("Stopping recording and processing audio...")
end

-- --------------------------------------------------
-- Get segments in numerical order
-- --------------------------------------------------

local function get_segments(directory)
	local files = vim.fn.globpath(directory, "*.wav", false, true)
	local segments = {}

	-- Only include numbered recording segments.

	for _, file in ipairs(files) do
		if vim.fn.fnamemodify(file, ":t"):match("^%d+%.wav$") then
			table.insert(segments, file)
		end
	end

	table.sort(segments, function(a, b)
		local na = tonumber(vim.fn.fnamemodify(a, ":t"):match("^(%d+)")) or 0

		local nb = tonumber(vim.fn.fnamemodify(b, ":t"):match("^(%d+)")) or 0

		return na < nb
	end)

	return segments
end

-- --------------------------------------------------
-- Delete last recorded segment
-- --------------------------------------------------

function M.delete_last()
	if state.job or state.processing then
		notify("Stop recording and wait for processing to finish.", vim.log.levels.WARN)
		return
	end

	local project = get_project()

	if not project then
		return
	end

	local files = get_segments(project.segments)

	if #files == 0 then
		notify("No recording segments to delete.", vim.log.levels.WARN)
		return
	end

	local last = files[#files]
	local filename = vim.fn.fnamemodify(last, ":t")

	if vim.fn.delete(last) == 0 then
		notify("Deleted recording segment: " .. filename)
	else
		notify("Could not delete " .. filename, vim.log.levels.ERROR)
	end
end

-- --------------------------------------------------
-- Concatenate recordings
-- --------------------------------------------------

function M.finalize()
	if state.job or state.processing then
		notify("Wait for recording and trimming to finish.", vim.log.levels.WARN)
		return
	end

	if not exists("ffmpeg") then
		notify("FFmpeg is missing.", vim.log.levels.ERROR)
		return
	end

	local project = get_project()

	if not project then
		return
	end

	local files = get_segments(project.segments)

	if #files == 0 then
		notify("No audio segments found.", vim.log.levels.WARN)
		return
	end

	local list = {}

	for _, file in ipairs(files) do
		local filename = vim.fn.fnamemodify(file, ":t")
		table.insert(list, "file 'segments/" .. filename .. "'")
	end

	local list_file = project.recording .. "/concat.txt"

	vim.fn.writefile(list, list_file)

	notify("Merging " .. #files .. " recordings...")

	vim.fn.jobstart({
		"ffmpeg",
		"-y",
		"-loglevel",
		"error",
		"-f",
		"concat",
		"-safe",
		"0",
		"-i",
		"concat.txt",
		"-c:a",
		"copy",
		project.output,
	}, {
		cwd = project.recording,

		on_exit = function(_, code)
			vim.schedule(function()
				if code == 0 then
					notify("Final audio created: " .. project.output)
				else
					notify("FFmpeg concatenation failed.", vim.log.levels.ERROR)
				end
			end)
		end,
	})
end

-- --------------------------------------------------
-- Playback
-- --------------------------------------------------

function M.play()
	if not exists("ffplay") then
		notify("ffplay was not found.", vim.log.levels.ERROR)
		return
	end

	local project = get_project()

	if not project then
		return
	end

	if vim.fn.filereadable(project.output) == 0 then
		notify("Final audio does not exist. Merge recordings first.", vim.log.levels.WARN)
		return
	end

	if state.player then
		vim.fn.jobstop(state.player)
		state.player = nil
	end

	state.player = vim.fn.jobstart({
		"ffplay",
		"-nodisp",
		"-autoexit",
		"-loglevel",
		"error",
		project.output,
	}, {
		on_exit = function()
			state.player = nil
		end,
	})

	if state.player <= 0 then
		state.player = nil
		notify("Could not start audio playback.", vim.log.levels.ERROR)
	end
end

-- --------------------------------------------------
-- Open recording directory
-- --------------------------------------------------

function M.open_directory()
	local project = get_project()

	if not project then
		return
	end

	mkdir(project.segments)

	if not exists("xdg-open") then
		notify("xdg-open was not found.", vim.log.levels.ERROR)
		return
	end

	vim.fn.jobstart({
		"xdg-open",
		project.recording,
	}, {
		detach = true,
	})
end

-- --------------------------------------------------
-- Setup
-- --------------------------------------------------

function M.setup()
	vim.api.nvim_create_user_command("Rec", function(opts)
		local actions = {
			start = M.start,
			stop = M.stop,
			finalize = M.finalize,
			play = M.play,
			open = M.open_directory,
		}

		local action = actions[opts.args]

		if action then
			action()
		else
			notify("Usage: :Rec start|stop|finalize|play|open", vim.log.levels.WARN)
		end
	end, {
		nargs = 1,
		complete = function()
			return { "start", "stop", "finalize", "play", "open" }
		end,
	})

	local keys = {
		{ "<leader>rr", M.start, "Start voice recording" },
		{ "<leader>rs", M.stop, "Stop voice recording" },
		{ "<leader>rf", M.finalize, "Merge voice recordings" },
		{ "<leader>rp", M.play, "Play final voice recording" },
		{ "<leader>rx", M.open_directory, "Open recording directory" },
		{ "<leader>rd", M.delete_last, "Delete last recording segment" },
	}

	for _, key in ipairs(keys) do
		vim.keymap.set("n", key[1], key[2], {
			desc = key[3],
			silent = true,
		})
	end
end

return M
