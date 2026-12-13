return {
	{
		"rebelot/kanagawa.nvim",
		lazy = false,
		priority = 1000,

		config = function()
			vim.opt.termguicolors = true

			require("kanagawa").setup({
				transparent = true,
				theme = "dragon",
			})

			vim.cmd.colorscheme("kanagawa-dragon")

			require("config.theme_style").setup()
		end,
	},
}
