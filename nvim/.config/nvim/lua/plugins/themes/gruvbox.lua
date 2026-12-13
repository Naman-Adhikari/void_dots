return {
	{
		"ellisonleao/gruvbox.nvim",
		lazy = false,
		priority = 1000,

		opts = {
			contrast = "medium",
			palette_overrides = {},
			overrides = {},
			transparent_mode = true,
		},

		config = function(_, opts)
			require("gruvbox").setup(opts)

			vim.opt.background = "dark"
			vim.cmd.colorscheme("gruvbox")

			require("config.theme_style").setup()
		end,
	},
}
