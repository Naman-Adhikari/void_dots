return {
	"Kicamon/markdown-table-mode.nvim",
	config = function()
		require("markdown-table-mode").setup({
			filetype = {
				"*.md",
			},
			options = {
				auto_start = true, -- start the plugin automatically in markdown buffers
				insert = true, -- when typing "|"
				insert_leave = true, -- when leaving insert
				pad_separator_line = false, -- add space in separator line
				align_style = "default", -- alignment of new/unnamed columns: default, left, center, right
			},
		})
	end,
}
