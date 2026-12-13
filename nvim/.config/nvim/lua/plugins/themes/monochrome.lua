return {
	{
		"kdheepak/monochrome.nvim",
		lazy = false,
		priority = 1000,

		config = function()
			vim.opt.termguicolors = true
			vim.cmd.colorscheme("monochrome")

			require("config.theme_style").setup()
		end,
	},
}
