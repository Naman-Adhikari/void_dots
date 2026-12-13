return {
	{
		"scottmckendry/cyberdream.nvim",
		lazy = false,
		priority = 1000,

		config = function()
			vim.opt.termguicolors = true

			require("cyberdream").setup({
				transparent = true,
			})

			vim.cmd.colorscheme("cyberdream")

			require("config.theme_style").setup()
		end,
	},
}
