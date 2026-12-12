return {
	"etieppo/scaled_markdown.nvim",
	ft = "markdown",
	opts = {
		enabled = true,
		file_types = { "markdown" },
		renderer = "graphics",

		-- =====================================================
		-- GENERAL
		-- =====================================================

		reveal = {
			cursor_line = true,
			visual_selection = true,
		},

		window_options = {
			conceallevel = 2,
			concealcursor = "",
		},

		max_width = 110,

		-- YELLOW → BLUE → BLACK → BLUE → YELLOW
		gradient = {
			steps = 24,
			colors = {
				"#FFF0A6", -- Pale gold
				"#FFD447", -- Golden yellow
				"#398BFF", -- Electric blue
				"#101522", -- Midnight black
				"#163B78", -- Deep blue
				"#398BFF", -- Electric blue
				"#FFD447", -- Golden yellow
			},
		},

		-- =====================================================
		-- TERMINAL
		-- =====================================================

		terminal = {
			fallback_cell_width_pixels = 10,
			fallback_cell_height_pixels = 22,
			allow_tmux_passthrough = true,
			graphics_protocol = "auto",
		},

		-- =====================================================
		-- IMAGES AND VIDEOS
		-- =====================================================

		images = {
			enabled = true,
			command = "magick",
			animate = true,
			ffmpeg = "ffmpeg",
			video_frame_rate = 12,
			smooth_scroll = true,

			keys = {
				play = "<CR>",
				open = "<CR>",
				fullscreen = "f",
				pan_left = "h",
				pan_right = "l",
				zoom_in = "+",
				zoom_out = "-",
			},
		},

		-- =====================================================
		-- MERMAID DIAGRAMS
		-- =====================================================

		diagrams = {
			mermaid = {
				enabled = true,
				command = "mmdc",
			},
		},

		-- =====================================================
		-- LINKS
		-- =====================================================

		links = {
			keys = {
				follow = "<CR>",
			},
		},

		-- =====================================================
		-- MARKDOWN ELEMENTS
		-- =====================================================

		mods = {
			-- HEADINGS
			heading = {
				style = "accent",
				link_color = true,
				icon_gap = " ",
				icon_position = "middle",

				fg = {
					"#FFD447",
					"#398BFF",
					"#9BD8FF",
				},

				h1 = {
					graphics = {
						line_height = 1.5,
					},
				},

				h2 = {
					graphics = {
						line_height = 1.2,
					},
				},

				h3 = {
					graphics = {
						line_height = 1.0,
					},
				},

				h4 = {
					style = "accent",
				},

				h5 = {
					style = "muted",
				},

				h6 = {
					style = "muted",
					fg = "#A6B9D8",
				},
			},

			-- INLINE TEXT
			text = {
				conceal_delimiters = true,
			},

			-- INLINE CODE
			inline_code = {
				fg = "#FFD447",
				bg = "#151B29",
				delimiter_replacement = " ",
			},

			-- LATEX
			latex = {
				enabled = false,
			},

			-- LISTS
			list = {
				l1 = {
					icon = "●",
				},
				l2 = {
					icon = "○",
				},
				l3 = {
					icon = "◆",
				},
				l4 = {
					icon = "◇",
				},
			},

			-- CHECKBOXES
			checkbox = {
				checked = {
					icon = "󰄵",
				},
				unchecked = {
					icon = "󰄱",
				},
			},

			-- QUOTES AND CALLOUTS
			quote = {
				bar = "▌",

				NOTE = {
					icon = "󰋽 ",
					title = "NOTE",
					color = "#398BFF",
				},

				TIP = {
					icon = "󰌵 ",
					title = "TIP",
					color = "#FFD447",
				},

				IMPORTANT = {
					icon = "󰅾 ",
					title = "IMPORTANT",
					color = "#9BD8FF",
				},

				WARNING = {
					icon = "󰀪 ",
					title = "WARNING",
					color = "#FFD447",
				},

				CAUTION = {
					icon = "󰳦 ",
					title = "CAUTION",
					color = "#398BFF",
				},
			},

			-- CODE BLOCKS
			code_block = {
				min_width = 40,
				horizontal_padding = 1,

				languages = {
					lua = {
						icon = "󰢱",
					},
					python = {
						icon = "󰌠",
					},
					rust = {
						icon = "󱘗",
					},
					c = {
						icon = "",
					},
					cpp = {
						icon = "",
					},
					bash = {
						icon = "",
					},
					sh = {
						icon = "",
					},
					markdown = {
						icon = "󰍔",
					},
					unknown = {
						icon = "󰈙",
					},
				},
			},

			-- TABLES
			table = {
				cell_padding = 1,
				min_column_width = 3,

				fg = {
					"#FFD447",
					"#398BFF",
					"#9BD8FF",
				},

				row_underline = {
					enabled = true,
					fg = "#244B82",
				},

				row_stripes = {
					enabled = true,
					bg = "#151B29",
					fg = "#E5EDFF",
				},
			},

			-- LINKS
			link = {
				icon = "󰌷 ",
				autolink = {
					icon = "⌁ ",
				},
			},

			link_reference = {
				icon = "¶ ",
			},

			-- IMAGES
			image = {
				icon = "󰋫 ",
			},

			-- HORIZONTAL RULES
			thematic_break = {
				character = "━",
			},

			-- HTML
			html_tag = {
				elements = {
					kbd = {
						highlight = "ScaledMarkdownHtmlKeyboard",
						padding = " ",
					},
					a = {
						icon = "󰌷 ",
					},
					img = {
						icon = "󰋫 ",
					},
					video = {
						icon = "󰕧 ",
					},
				},

				conceal_comments = false,
			},

			html_block = {
				conceal_comments = true,
			},
		},
	},
}
