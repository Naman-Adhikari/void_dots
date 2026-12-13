return {
	{
		"akinsho/bufferline.nvim",
		version = "*",
		dependencies = {
			"nvim-tree/nvim-web-devicons",
		},
		event = "VeryLazy",

		opts = function()
			-- Pull accent color directly from your active Neovim theme
			local function get_hl_fg(group, fallback)
				local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
				return hl and hl.fg and string.format("#%06x", hl.fg) or fallback
			end

			local accent = get_hl_fg("Function", "#7aa2f7")
			local bg_fill = "#0c0e14"
			local bg_inactive = "#141720"
			local bg_active = "#1e222e"

			return {
				options = {
					mode = "buffers",
					numbers = "none",

					close_command = "bdelete! %d",
					right_mouse_command = "bdelete! %d",
					left_mouse_command = "buffer %d",

					indicator = {
						style = "none",
					},

					buffer_close_icon = "✕",
					modified_icon = "●",
					close_icon = "✕",
					left_trunc_marker = "",
					right_trunc_marker = "",

					max_name_length = 18,
					max_prefix_length = 15,
					tab_size = 18,

					diagnostics = "nvim_lsp",
					diagnostics_update_in_insert = false,
					diagnostics_indicator = function(count)
						return " 󰍥 " .. count
					end,

					offsets = {
						{
							filetype = "neo-tree",
							text = "EXPLORER",
							text_align = "center",
							separator = true,
						},
					},

					color_icons = true,
					show_buffer_icons = true,
					show_buffer_close_icons = true,
					show_close_icon = false,
					show_tab_indicators = false,
					show_duplicate_prefix = true,
					persist_buffer_sort = true,

					separator_style = "thin",
					enforce_regular_tabs = false,
					always_show_bufferline = true, -- Hides bufferline when only 1 buffer is open

					hover = {
						enabled = true,
						delay = 200,
						reveal = { "close" },
					},
				},

				highlights = {
					fill = {
						bg = bg_fill,
					},

					-- INACTIVE TABS (no underline)
					background = {
						bg = bg_inactive,
					},
					buffer_visible = {
						bg = bg_inactive,
					},
					close_button = {
						fg = bg_inactive,
						bg = bg_inactive,
					},
					close_button_visible = {
						fg = bg_inactive,
						bg = bg_inactive,
					},
					modified = {
						bg = bg_inactive,
					},
					modified_visible = {
						bg = bg_inactive,
					},
					diagnostic = {
						bg = bg_inactive,
					},
					diagnostic_visible = {
						bg = bg_inactive,
					},
					duplicate = {
						bg = bg_inactive,
						italic = true,
					},
					duplicate_visible = {
						bg = bg_inactive,
						italic = true,
					},
					separator = {
						fg = bg_fill,
						bg = bg_inactive,
					},
					separator_visible = {
						fg = bg_fill,
						bg = bg_inactive,
					},

					-- ACTIVE TAB ONLY (theme-colored bottom underline)
					buffer_selected = {
						bg = bg_active,
						bold = true,
						italic = true,
						underline = true,
						sp = accent,
					},
					close_button_selected = {
						bg = bg_active,
						underline = true,
						sp = accent,
					},
					modified_selected = {
						bg = bg_active,
						underline = true,
						sp = accent,
					},
					diagnostic_selected = {
						bg = bg_active,
						underline = true,
						sp = accent,
					},
					duplicate_selected = {
						bg = bg_active,
						italic = true,
						underline = true,
						sp = accent,
					},
					separator_selected = {
						fg = bg_fill,
						bg = bg_active,
						underline = true,
						sp = accent,
					},
				},
			}
		end,
	},
}
