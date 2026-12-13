return {
	{
		"itsfernn/vimtex-follow",
		dependencies = {
			"lervag/vimtex",
		},
		lazy = false,

		config = function()
			require("vimtex-follow").setup({
				keymap = "<leader>lf",
				trigger = "moved",
				debounce = 50,
				notify = true,
			})

			-- Restore Neovim focus after Zathura forward search
			local group = vim.api.nvim_create_augroup("VimtexZathuraFocus", { clear = true })

			vim.api.nvim_create_autocmd("User", {
				group = group,
				pattern = "VimtexEventView",
				callback = function()
					vim.cmd("call b:vimtex.viewer.xdo_focus_vim()")
				end,
			})
		end,
	},
}
