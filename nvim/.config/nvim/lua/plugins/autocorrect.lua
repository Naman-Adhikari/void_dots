return {
	"chris-ritsen/autocorrect.nvim",
	config = function()
		local autocorrect = require("autocorrect")

		autocorrect.setup({
			auto_load_abbreviations = false,
			batch_size = 250,
		})

		vim.keymap.set("n", "<leader>d", autocorrect.autocorrect_paragraph, {
			desc = "Autocorrect paragraph",
		})

		vim.keymap.set("n", "<leader>a", function()
			autocorrect.load_abbreviations()
		end, {
			desc = "Load autocorrect abbreviations",
		})
	end,
}
