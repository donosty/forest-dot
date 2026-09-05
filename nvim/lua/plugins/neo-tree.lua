return {
    {
        "nvim-neo-tree/neo-tree.nvim",

        branch = "v3.x",

        dependencies = {
            "nvim-lua/plenary.nvim",
            "MunifTanjim/nui.nvim",
            "nvim-tree/nvim-web-devicons",
        },

        config = function()
            local c = require("theme.forest").colors

            require("neo-tree").setup({
                close_if_last_window = true,

                popup_border_style = "rounded",

                enable_git_status = true,
                enable_diagnostics = true,

                source_selector = {
                    winbar = true,

                    statusline = false,

                    sources = {
                        {
                            source = "filesystem",
                            display_name = "󰉓 Files",
                        },

                        {
                            source = "buffers",
                            display_name = "󰈔 Buffers",
                        },

                        {
                            source = "git_status",
                            display_name = " Git",
                        },
                    },
                },

                default_component_configs = {
                    container = {
                        enable_character_fade = false,
                    },

                    indent = {
                        indent_size = 2,

                        padding = 1,

                        with_markers = true,

                        indent_marker = "│",

                        last_indent_marker = "└",

                        expander_collapsed = "",
                        expander_expanded = "",
                    },

                    icon = {
                        folder_closed = "",
                        folder_open = "",
                        folder_empty = "",

                        default = "󰈚",
                    },

                    modified = {
                        symbol = "●",
                        highlight = "NeoTreeModified",
                    },

                    name = {
                        trailing_slash = false,

                        use_git_status_colors = true,
                    },

                    git_status = {
                        symbols = {
                            added = "✚",
                            modified = "",
                            deleted = "✖",
                            renamed = "",
                            untracked = "",
                            ignored = "◌",
                            unstaged = "",
                            staged = "✓",
                            conflict = "",
                        },
                    },
                },

                window = {
                    position = "left",

                    width = 32,

                    mappings = {
                        ["<space>"] = "toggle_node",

                        ["<cr>"] = "open",

                        ["o"] = "open",

                        ["s"] = "open_split",

                        ["v"] = "open_vsplit",

                        ["t"] = "open_tabnew",

                        ["a"] = "add",

                        ["d"] = "delete",

                        ["r"] = "rename",

                        ["c"] = "copy",

                        ["m"] = "move",

                        ["q"] = "close_window",

                        ["R"] = "refresh",
                    },
                },

                filesystem = {
                    follow_current_file = {
                        enabled = true,
                    },

                    hijack_netrw_behavior = "open_default",

                    use_libuv_file_watcher = true,

                    filtered_items = {
                        visible = false,

                        hide_dotfiles = false,

                        hide_gitignored = false,

                        hide_by_name = {
                            ".DS_Store",
                            "thumbs.db",
                        },
                    },
                },

                buffers = {
                    follow_current_file = {
                        enabled = true,
                    },

                    group_empty_dirs = true,
                },

                git_status = {
                    window = {
                        position = "float",

                        popup = {
                            size = {
                                height = "80%",
                                width = "90%",
                            },
                        },
                    },
                },
            })

            -- =====================================================
            -- NEO-TREE COLORS
            -- =====================================================

            vim.api.nvim_set_hl(0, "NeoTreeNormal", {
                fg = c.text,
                bg = c.bg_dark,
            })

            vim.api.nvim_set_hl(0, "NeoTreeNormalNC", {
                fg = c.muted,
                bg = c.bg_dark,
            })

            vim.api.nvim_set_hl(0, "NeoTreeEndOfBuffer", {
                fg = c.bg_dark,
                bg = c.bg_dark,
            })

            vim.api.nvim_set_hl(0, "NeoTreeDirectoryName", {
                fg = c.green_light,
                bold = true,
            })

            vim.api.nvim_set_hl(0, "NeoTreeDirectoryIcon", {
                fg = c.green,
            })

            vim.api.nvim_set_hl(0, "NeoTreeRootName", {
                fg = c.white,
                bold = true,
            })

            vim.api.nvim_set_hl(0, "NeoTreeFileName", {
                fg = c.text,
            })

            vim.api.nvim_set_hl(0, "NeoTreeFileNameOpened", {
                fg = c.white,
                bold = true,
            })

            vim.api.nvim_set_hl(0, "NeoTreeFloatBorder", {
                fg = c.green_light,
                bg = c.bg_float,
            })

            vim.api.nvim_set_hl(0, "NeoTreeFloatTitle", {
                fg = c.green_light,
                bg = c.bg_float,
                bold = true,
            })

            vim.api.nvim_set_hl(0, "NeoTreeCursorLine", {
                bg = c.forest,
            })

            vim.api.nvim_set_hl(0, "NeoTreeGitAdded", {
                fg = c.green_light,
            })

            vim.api.nvim_set_hl(0, "NeoTreeGitModified", {
                fg = c.yellow,
            })

            vim.api.nvim_set_hl(0, "NeoTreeGitDeleted", {
                fg = c.red,
            })

            vim.api.nvim_set_hl(0, "NeoTreeGitUntracked", {
                fg = c.green,
            })

            vim.api.nvim_set_hl(0, "NeoTreeGitConflict", {
                fg = c.red,
                bold = true,
            })

            vim.api.nvim_set_hl(0, "NeoTreeDimText", {
                fg = c.muted,
            })
        end,
    },
}
