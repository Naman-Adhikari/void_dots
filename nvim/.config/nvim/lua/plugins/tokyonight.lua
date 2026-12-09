--return {
--"EdenEast/nightfox.nvim",
--lazy = false,
--priority = 1000,
--config = function()
--vim.cmd.colorscheme("carbonfox")
--vim.api.nvim_set_hl(0, "Visual", {
--fg = "#b07913",
--bg = "#ffffff",
--})
--
--vim.api.nvim_set_hl(0, "VisualNOS", {
--fg = "#b07913",
--bg = "#ffffff",
--})
--end,
--}
--
--return {
--"rebelot/kanagawa.nvim",
--lazy = false,
--priority = 1000,
--config = function()
--vim.cmd.colorscheme("kanagawa-dragon")
--end,
--}

--return {
--"scottmckendry/cyberdream.nvim",
--lazy = false,
--priority = 1000,
--config = function()
--vim.cmd("colorscheme cyberdream")
--end,
--}

--return {
--"ellisonleao/gruvbox.nvim",
--priority = 1000,
--opts = {
--contrast = "medium", -- or "soft", "medium"
--palette_overrides = {},
--overrides = {},
--transparent_mode = true,
--},
--config = function(_, opts)
--require("gruvbox").setup(opts)
--vim.cmd("colorscheme gruvbox")
--end,
--}

--return {
--"folke/tokyonight.nvim",
--lazy = false,
--priority = 1000,
--config = function()
--vim.cmd.colorscheme("tokyonight-night")
--end,
--}

--return {
--"NTBBloodbath/doom-one.nvim",
--lazy = false,
--priority = 1000,
--config = function()
--vim.cmd.colorscheme("doom-one")
--end,
--}

--return {
--"kdheepak/monochrome.nvim",
--lazy = false,
--priority = 1000,
--config = function()
--vim.cmd.colorscheme("monochrome")
--end,
--}

return {
	"savq/melange-nvim",
	lazy = false,
	priority = 1000,
	config = function()
		vim.cmd.colorscheme("melange")
		local transparent_groups = {
			"Normal",
			"NormalNC",
			"SignColumn",
			"EndOfBuffer",
			"FoldColumn",
			"NormalFloat",
			"FloatBorder",
			"Pmenu",
			"TelescopeNormal",
			"TelescopeBorder",
		}

		for _, group in ipairs(transparent_groups) do
			vim.api.nvim_set_hl(0, group, {
				bg = "NONE",
			})
		end
		vim.api.nvim_set_hl(0, "Visual", {
			fg = "#f5b847",
			bg = "#ffffff",
		})

		vim.api.nvim_set_hl(0, "VisualNOS", {
			fg = "#f5b847",
			bg = "#ffffff",
		})
		vim.api.nvim_set_hl(0, "IncSearch", {
			fg = "#f5b847",
			bg = "#ffffff",
			bold = true,
		})

		vim.api.nvim_set_hl(0, "CurSearch", {
			fg = "#f5b847",
			bg = "#ffffff",
			bold = true,
		})
	end,
}
