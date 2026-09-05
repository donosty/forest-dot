return {
    {
        "nvim-lualine/lualine.nvim",
        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },
        config = function()
            local c = require("theme.forest").colors
	    local lualine_theme = { 
		    normal = {
			a = {
			    fg = c.bg,
			    bg = c.green,
			    gui = "bold",
			},

			b = {
			    fg = c.text,
			    bg = "NONE",
			},

			c = {
			    fg = c.text,
			    bg = "NONE",
			},

			x = {
			    fg = c.text,
			    bg = "NONE",
			},

			y = {
			    fg = c.text,
			    bg = "NONE",
			},

			z = {
			    fg = c.bg,
			    bg = c.green_light,
			    gui = "bold",
			},
		    },

		    insert = {
			a = {
			    fg = c.bg,
			    bg = c.green_light,
			    gui = "bold",
			},

			b = {
			    fg = c.text,
			    bg = "NONE",
			},

			c = {
			    fg = c.text,
			    bg = "NONE",
			},

			x = {
			    fg = c.text,
			    bg = "NONE",
			},

			y = {
			    fg = c.text,
			    bg = "NONE",
			},

			z = {
			    fg = c.bg,
			    bg = c.green_light,
			    gui = "bold",
			},
		    },

		    visual = {
			a = {
			    fg = c.bg,
			    bg = c.yellow,
			    gui = "bold",
			},

			b = {
			    fg = c.text,
			    bg = "NONE",
			},

			c = {
			    fg = c.text,
			    bg = "NONE",
			},

			x = {
			    fg = c.text,
			    bg = "NONE",
			},

			y = {
			    fg = c.text,
			    bg = "NONE",
			},

			z = {
			    fg = c.bg,
			    bg = c.green_light,
			    gui = "bold",
			},
		    },

		    replace = {
			a = {
			    fg = c.bg,
			    bg = c.red,
			    gui = "bold",
			},

			b = {
			    fg = c.text,
			    bg = "NONE",
			},

			c = {
			    fg = c.text,
			    bg = "NONE",
			},

			x = {
			    fg = c.text,
			    bg = "NONE",
			},

			y = {
			    fg = c.text,
			    bg = "NONE",
			},

			z = {
			    fg = c.bg,
			    bg = c.green_light,
			    gui = "bold",
			},
		    },

		    command = {
			a = {
			    fg = c.bg,
			    bg = c.purple,
			    gui = "bold",
			},

			b = {
			    fg = c.text,
			    bg = "NONE",
			},

			c = {
			    fg = c.text,
			    bg = "NONE",
			},

			x = {
			    fg = c.text,
			    bg = "NONE",
			},

			y = {
			    fg = c.text,
			    bg = "NONE",
			},

			z = {
			    fg = c.bg,
			    bg = c.green_light,
			    gui = "bold",
			},
		    },

		    terminal = {
			a = {
			    fg = c.bg,
			    bg = c.blue,
			    gui = "bold",
			},

			b = {
			    fg = c.text,
			    bg = "NONE",
			},

			c = {
			    fg = c.text,
			    bg = "NONE",
			},

			x = {
			    fg = c.text,
			    bg = "NONE",
			},

			y = {
			    fg = c.text,
			    bg = "NONE",
			},

			z = {
			    fg = c.bg,
			    bg = c.green_light,
			    gui = "bold",
			},
		    },

		    inactive = {
			a = {
			    fg = c.muted,
			    bg = "NONE",
			},

			b = {
			    fg = c.muted,
			    bg = "NONE",
			},

			c = {
			    fg = c.muted,
			    bg = "NONE",
			},

			x = {
			    fg = c.muted,
			    bg = "NONE",
			},

			y = {
			    fg = c.muted,
			    bg = "NONE",
			},

			z = {
			    fg = c.muted,
			    bg = "NONE",
			},
		    },
	    }

            require("lualine").setup({
                options = {
                    theme = lualine_theme,

                    component_separators = {
                        left = "│",
                        right = "│",
                    },

                    section_separators = {
                        left = "",
                        right = "",
                    },

                    globalstatus = true,

                    disabled_filetypes = {
                        statusline = {
                            "dashboard",
                            "alpha",
                        },
                    },
                },

                sections = {

                    -- =================================================
                    -- LEFT
                    -- =================================================

		    lualine_a = {
		        {
			    function()
			        local modes = {
				    n = "NORMAL",
				    i = "INSERT",
				    v = "VISUAL",
				    V = "V-LINE",
				    ["\22"] = "V-BLOCK",
				    c = "COMMAND",
				    R = "REPLACE",
				    t = "TERMINAL",
			        }

			        return "󰣇 " .. (modes[vim.fn.mode()] or vim.fn.mode())
			    end,

			    color = function()
			        local mode = vim.fn.mode()

			        local colors = {
				    n = c.green,
				    i = c.green_light,
				    v = c.yellow,
				    V = c.yellow,
				    ["\22"] = c.yellow,
				    c = c.purple,
				    R = c.red,
				    t = c.blue,
			        }

			        return {
				    fg = c.bg,
				    bg = colors[mode] or c.green,
				    gui = "bold",
			        }
			    end,

			    padding = {
			        left = 1,
			        right = 1,
			    },
		        },
		    },

                    lualine_b = {
			{
			    "filename",

			    file_status = true,
			    newfile_status = true,

			    path = 1,

			    symbols = {
				modified = " ●",
				readonly = " ",
				unnamed = "[No Name]",
				newfile = " 󰎔",
			    },

			    color = {
				fg = c.white,
				bg = c.forest_dark,
				gui = "bold",
			    },

			    padding = {
				left = 1,
				right = 1,
			    },
			},

			{
			    "filetype",

			    icon_only = false,

			    color = {
				fg = c.bg,
				bg = c.green_light,
				gui = "bold",
			    },

			    padding = {
				left = 1,
				right = 1,
			    },
			},
                    },

                    lualine_c = {
			    {
				"branch",

				icon = "",

				color = {
				    fg = c.bg,
				    bg = c.yellow,
				    gui = "bold",
				},

				padding = {
				    left = 1,
				    right = 1,
				},
			    },

			    {
				"diff",

				symbols = {
				    added = "+",
				    modified = "~",
				    removed = "-",
				},

				diff_color = {
				    added = {
					fg = c.green_light,
				    },

				    modified = {
					fg = c.yellow,
				    },

				    removed = {
					fg = c.red,
				    },
				},

				color = {
				    fg = c.text,
				    bg = c.bg_dark,
				},

				padding = {
				    left = 1,
				    right = 1,
				},
			    },
                   },

                    -- =================================================
                    -- RIGHT
                    -- =================================================

                    lualine_x = {

                        {
                            "encoding",

                            fmt = function(str)
                                return str == "utf-8" and "UTF-8" or str
                            end,

                            color = {
                                fg = c.muted,
                                bg = c.bg_dark,
                            },
                        },

                        {
                            "fileformat",

                            color = {
                                fg = c.muted,
                                bg = c.bg_dark,
                            },
                        },
                    },

                    lualine_y = {

                        {
                            "progress",

                            color = {
                                fg = c.text,
                                bg = c.bg_dark,
                            },
                        },
                    },

                    lualine_z = {

                        {
                            "location",

                            color = {
                                fg = c.green_light,
                                bg = c.bg_dark,
                                gui = "bold",
                            },
                        },
                    },
                },

                inactive_sections = {

                    lualine_a = {},

                    lualine_b = {
                        {
                            "filename",

                            path = 1,

                            color = {
                                fg = c.muted,
                                bg = c.bg_dark,
                            },
                        },
                    },

                    lualine_c = {},

                    lualine_x = {},
                    lualine_y = {},
                    lualine_z = {},
                },
            })
        end,
    },
}
