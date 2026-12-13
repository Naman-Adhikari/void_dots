return {
	"nvim-lualine/lualine.nvim",
	dependencies = {
		"nvim-tree/nvim-web-devicons",
	},

	event = "VeryLazy",

	opts = {
		options = {
			theme = "auto",
			globalstatus = true,

			component_separators = {
				left = "│",
				right = "│",
			},

			section_separators = {
				left = "",
				right = "",
			},

			disabled_filetypes = {
				statusline = {
					"dashboard",
					"alpha",
					"starter",
					"neo-tree",
				},
			},

			always_divide_middle = true,
		},

		sections = {
			lualine_a = {
				{
					"mode",
					fmt = function(str)
						return str:upper()
					end,
					separator = { right = " " },
				},
			},

			lualine_b = {
				{
					"branch",
					icon = "",
				},
				{
					"diff",
					symbols = {
						added = " ",
						modified = " ",
						removed = " ",
					},
				},
				{
					"diagnostics",
					sources = { "nvim_diagnostic" },
					symbols = {
						error = " ",
						warn = " ",
						info = " ",
						hint = "󰌵 ",
					},
				},
			},

			lualine_c = {
				{
					"filename",
					path = 1,
					shorting_target = 40,
					symbols = {
						modified = " ●",
						readonly = " ",
						unnamed = "[No Name]",
					},
				},
			},

			lualine_x = {
				"encoding",
				{
					"fileformat",
					symbols = {
						unix = "LF",
						dos = "CRLF",
						mac = "CR",
					},
				},
				{
					"filetype",
					icon_only = false,
				},
			},

			lualine_y = {
				{
					"progress",
					icon = "󰦪",
				},
			},

			lualine_z = {
				{
					"location",
					icon = "󰍉",
				},
			},
		},

		inactive_sections = {
			lualine_a = {},
			lualine_b = {},

			lualine_c = {
				{
					"filename",
					path = 1,
				},
			},

			lualine_x = {
				"location",
			},

			lualine_y = {},
			lualine_z = {},
		},

		extensions = {
			"neo-tree",
			"lazy",
			"mason",
			"trouble",
			"quickfix",
		},
	},
}
