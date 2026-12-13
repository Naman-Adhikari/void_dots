return {
	"OXY2DEV/markview.nvim",
	lazy = false,

	opts = {
		preview = {
			enable = true,
			icon_provider = "internal",

			modes = { "n", "no", "c" },
			hybrid_modes = { "i" },

			debounce = 50,
			max_buf_lines = 100,
		},

		markdown = {
			enable = true,

			-- =========================================
			-- HEADINGS
			-- =========================================
			headings = {
				enable = true,
				shift_width = 1,

				heading_1 = {
					style = "icon",
					icon = " 󰼏  ",
					hl = "MarkviewHeading1",
					sign = "󰌕 ",
					sign_hl = "MarkviewHeading1Sign",
				},

				heading_2 = {
					style = "icon",
					icon = " 󰎨  ",
					hl = "MarkviewHeading2",
					sign = "󰌖 ",
					sign_hl = "MarkviewHeading2Sign",
				},

				heading_3 = {
					style = "icon",
					icon = " 󰼑  ",
					hl = "MarkviewHeading3",
				},

				heading_4 = {
					style = "icon",
					icon = " 󰎲  ",
					hl = "MarkviewHeading4",
				},

				heading_5 = {
					style = "icon",
					icon = " 󰼓  ",
					hl = "MarkviewHeading5",
				},

				heading_6 = {
					style = "icon",
					icon = " 󰎴  ",
					hl = "MarkviewHeading6",
				},

				setext_1 = {
					style = "decorated",
					icon = " 󰌕 ",
					hl = "MarkviewHeading1",
					border = "━",
				},

				setext_2 = {
					style = "decorated",
					icon = " 󰌖 ",
					hl = "MarkviewHeading2",
					border = "─",
				},
			},

			-- =========================================
			-- CALLOUTS
			-- =========================================
			block_quotes = {
				enable = true,
				wrap = true,

				default = {
					border = "▋",
					hl = "MarkviewBlockQuoteDefault",
				},

				["NOTE"] = {
					preview = "󰋽 NOTE",
					hl = "MarkviewBlockQuoteNote",
					icon = "󰋽",
					title = true,
				},

				["TIP"] = {
					preview = "󰌶 TIP",
					hl = "MarkviewBlockQuoteOk",
					icon = "󰌶",
					title = true,
				},

				["IMPORTANT"] = {
					preview = "󰅾 IMPORTANT",
					hl = "MarkviewBlockQuoteSpecial",
					icon = "󰅾",
					title = true,
				},

				["WARNING"] = {
					preview = "󰀪 WARNING",
					hl = "MarkviewBlockQuoteWarn",
					icon = "󰀪",
					title = true,
				},

				["CAUTION"] = {
					preview = "󰳦 CAUTION",
					hl = "MarkviewBlockQuoteError",
					icon = "󰳦",
					title = true,
				},
			},

			-- =========================================
			-- CODE BLOCKS
			-- =========================================
			code_blocks = {
				enable = true,

				style = "block",
				border_hl = "MarkviewCode",
				info_hl = "MarkviewCodeInfo",

				label_direction = "right",
				label_hl = "MarkviewCodeInfo",

				min_width = 60,
				pad_amount = 2,
				pad_char = " ",

				sign = true,

				default = {
					block_hl = "MarkviewCode",
					pad_hl = "MarkviewCode",
				},
			},

			-- =========================================
			-- TABLES
			-- =========================================
			tables = {
				enable = true,
				strict = false,
				block_decorator = true,
				use_virt_lines = false,
			},

			-- =========================================
			-- OTHER MARKDOWN FEATURES
			-- =========================================
			horizontal_rules = {
				enable = true,
			},

			list_items = {
				enable = true,
			},

			metadata_minus = {
				enable = true,
			},

			metadata_plus = {
				enable = true,
			},
		},

		-- =============================================
		-- INLINE MARKDOWN
		-- =============================================
		markdown_inline = {
			enable = true,

			checkboxes = {
				enable = true,

				checked = {
					text = "󰗠",
					hl = "MarkviewCheckboxChecked",
					scope_hl = "MarkviewCheckboxChecked",
				},

				unchecked = {
					text = "󰄰",
					hl = "MarkviewCheckboxUnchecked",
					scope_hl = "MarkviewCheckboxUnchecked",
				},
			},

			inline_codes = {
				enable = true,
				hl = "MarkviewInlineCode",
				padding_left = " ",
				padding_right = " ",
			},

			hyperlinks = {
				enable = true,
				default = {
					icon = "󰌷 ",
					hl = "MarkviewHyperlink",
				},
			},

			images = {
				enable = true,

				default = {
					icon = "󰥶 ",
					hl = "MarkviewImage",
				},
			},

			highlights = {
				enable = true,

				default = {
					padding_left = " ",
					padding_right = " ",
					hl = "MarkviewPalette3",
				},
			},

			internal_links = {
				enable = true,
			},

			tags = {
				enable = true,
			},

			footnotes = {
				enable = true,
			},

			uri_autolinks = {
				enable = true,
			},

			emoji_shorthands = {
				enable = true,
			},
		},

		-- =============================================
		-- LATEX
		-- =============================================
		latex = {
			enable = false,

			blocks = {
				enable = true,
				hl = "MarkviewCode",
				pad_char = " ",
				pad_amount = 2,

				text = " 󰿈 LATEX ",
				text_hl = "MarkviewCodeInfo",
			},

			inlines = {
				enable = true,
			},
		},
	},

	-- =============================================
	-- CUSTOM HEADING COLORS
	-- =============================================
	config = function(_, opts)
		require("markview").setup(opts)

		local function apply_heading_colors()
			local colors = {
				MarkviewHeading1 = "#FF6B6B",
				MarkviewHeading2 = "#FFD166",
				MarkviewHeading3 = "#06D6A0",
				MarkviewHeading4 = "#4CC9F0",
				MarkviewHeading5 = "#B794F6",
				MarkviewHeading6 = "#F78CBA",
			}

			for group, color in pairs(colors) do
				vim.api.nvim_set_hl(0, group, {
					fg = color,
					bold = true,
				})
			end
		end

		apply_heading_colors()

		vim.api.nvim_create_autocmd("ColorScheme", {
			callback = apply_heading_colors,
		})
	end,
}
