return {
	"techwizrd/render-latex.nvim",
	ft = "markdown",
	opts = {
		render = {
			preset = "compact", -- "compact" or "presentation"
			font_size = 14,
			inline_symbols = true,
			live_preview = true,
			hide_on_cmdline = false,
		},
	},
}
