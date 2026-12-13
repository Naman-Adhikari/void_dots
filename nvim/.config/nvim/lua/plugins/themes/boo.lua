return {
	{
		"rockerBOO/boo-colorscheme-nvim",
		lazy = false,
		priority = 1000,

		config = function()
			vim.opt.termguicolors = true

			require("boo-colorscheme").use({
				italic = true,
				theme = "forest_stream",
			})

			vim.cmd.colorscheme("forest_stream")

			require("config.theme_style").setup()
		end,
	},
}
