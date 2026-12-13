return {
	{
		"folke/which-key.nvim",
		event = "VeryLazy",

		opts = {
			preset = "modern",
			delay = 300,
			expand = 1,
			notify = true,

			plugins = {
				marks = true,
				registers = true,
				spelling = {
					enabled = true,
					suggestions = 20,
				},
				presets = {
					operators = true,
					motions = true,
					text_objects = true,
					windows = true,
					nav = true,
					z = true,
					g = true,
				},
			},

			win = {
				border = "rounded",
				padding = { 1, 2 },
				title = true,
				title_pos = "center",
				zindex = 1000,
			},

			layout = {
				width = { min = 25, max = 55 },
				height = { min = 4, max = 25 },
				spacing = 3,
				align = "left",
			},

			icons = {
				breadcrumb = "»",
				separator = "│",
				group = "+",
				ellipsis = "…",
				mappings = true,
			},

			show_help = true,
			show_keys = true,

			keys = {
				scroll_down = "<c-d>",
				scroll_up = "<c-u>",
			},
		},

		keys = {
			{
				"<leader>?",
				function()
					require("which-key").show({ global = false })
				end,
				desc = "Buffer Local Keymaps",
			},
		},
	},
}
