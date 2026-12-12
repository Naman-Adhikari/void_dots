return {
	"nvim-treesitter/nvim-treesitter-context",
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
	},
	opts = {
		enable = true,
		max_lines = 3,
		min_window_height = 5,
		mode = "topline",
		line_numbers = false,
		separator = "─",
		multiline_threshold = 1,
	},
}
