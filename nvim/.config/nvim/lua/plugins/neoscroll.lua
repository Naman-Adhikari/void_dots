return {
	"karb94/neoscroll.nvim",

	opts = {
		mappings = {
			"<C-u>",
			"<C-d>",
			"<C-b>",
			"<C-f>",
			"<C-y>",
			"<C-e>",
			"zt",
			"zz",
			"zb",
		},

		hide_cursor = true,
		stop_eof = true,
		respect_scrolloff = false,
		cursor_scrolls_alone = true,

		duration_multiplier = 1.0,
		easing = "sine",

		pre_hook = nil,
		post_hook = nil,

		performance_mode = false,

		ignored_events = {
			"WinScrolled",
			"CursorMoved",
		},
	},

	config = function(_, opts)
		local neoscroll = require("neoscroll")

		neoscroll.setup(opts)

		vim.keymap.set("n", "<C-j>", function()
			neoscroll.scroll(5, {
				move_cursor = false,
				duration = 100,
			})
		end, { desc = "Smooth scroll down" })

		vim.keymap.set("n", "<C-k>", function()
			neoscroll.scroll(-5, {
				move_cursor = false,
				duration = 100,
			})
		end, { desc = "Smooth scroll up" })
	end,
}
