local M = {}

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

function M.apply()
	for _, group in ipairs(transparent_groups) do
		vim.api.nvim_set_hl(0, group, {
			bg = "NONE",
		})
	end

	local blue_highlights = {
		Visual = {
			fg = "#8ab4f8",
			bg = "#172b4d",
		},
		VisualNOS = {
			fg = "#8ab4f8",
			bg = "#172b4d",
		},
		IncSearch = {
			fg = "#8ab4f8",
			bg = "#172b4d",
			bold = true,
		},
		CurSearch = {
			fg = "#8ab4f8",
			bg = "#172b4d",
			bold = true,
		},
	}

	for group, colors in pairs(blue_highlights) do
		vim.api.nvim_set_hl(0, group, colors)
	end
end

function M.setup()
	vim.opt.termguicolors = true

	local group = vim.api.nvim_create_augroup("CustomThemeHighlights", { clear = true })

	vim.api.nvim_create_autocmd("ColorScheme", {
		group = group,
		callback = M.apply,
	})

	M.apply()
end

return M
