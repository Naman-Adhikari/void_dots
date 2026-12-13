return {
	{
		"zaldih/themery.nvim",
		lazy = false,

		config = function()
			require("themery").setup({
				themes = {
					{
						name = "Kanagawa Dragon",
						colorscheme = "kanagawa-dragon",
					},
					{
						name = "Cyberdream",
						colorscheme = "cyberdream",
					},
					{
						name = "Gruvbox Medium",
						colorscheme = "gruvbox",
						before = [[
                            vim.o.background = "dark"
                        ]],
					},
					{
						name = "Monochrome",
						colorscheme = "monochrome",
					},
					{
						name = "Melange",
						colorscheme = "melange",
					},
					{
						name = "NeoSolarized",
						colorscheme = "neosolarized",
					},
					{
						name = "Boo - Forest Stream",
						colorscheme = "forest_stream",
					},
					{
						name = "Boo - Radioactive Waste",
						colorscheme = "radioactive_waste",
					},
					{
						name = "Boo - Sunset Cloud",
						colorscheme = "sunset_cloud",
					},
					{
						name = "Boo - Crimson Moonlight",
						colorscheme = "crimson_moonlight",
					},
				},

				livePreview = true,

				-- Reapply your custom highlights after every theme change
				globalAfter = [[
                    require("config.theme_style").apply()
                ]],
			})

			vim.keymap.set("n", "<leader>at", "<cmd>Themery<CR>", {
				desc = "Theme Switcher",
			})
		end,
	},
}
