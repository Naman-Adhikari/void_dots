return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",

	config = function()
		require("nvim-treesitter").setup({})

		-- Install parsers
		require("nvim-treesitter").install({
			"python",
			"dart",
			"c",
			"cpp",
			"rust",
			"markdown",
			"markdown_inline",
		})

		-- Enable highlighting
		vim.api.nvim_create_autocmd("FileType", {
			pattern = {
				"python",
				"dart",
				"c",
				"cpp",
				"rust",
				"markdown",
			},
			callback = function(args)
				pcall(vim.treesitter.start, args.buf)
			end,
		})

		-- Enable folding
		vim.opt.foldenable = true
		vim.opt.foldmethod = "expr"
		vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
	end,
}
