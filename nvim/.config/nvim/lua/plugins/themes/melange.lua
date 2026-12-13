return {
	{
		"savq/melange-nvim",
		lazy = false,
		priority = 1000,

		config = function()
			vim.opt.termguicolors = true
			vim.cmd.colorscheme("melange")

			require("config.theme_style").setup()
		end,
	},
}
