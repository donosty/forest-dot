return {
    {
        "nvim-telescope/telescope.nvim",
        tag = "0.1.8",

        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-tree/nvim-web-devicons",
        },

        config = function()
            local telescope = require("telescope")
            local actions = require("telescope.actions")

            telescope.setup({
                defaults = {
                    prompt_prefix = "  ",
                    selection_caret = "  ",

                    path_display = {
                        "smart",
                    },

                    sorting_strategy = "ascending",

                    layout_strategy = "horizontal",

                    layout_config = {
                        horizontal = {
                            prompt_position = "top",

                            preview_width = 0.55,

                            results_width = 0.45,
                        },

                        width = 0.90,
                        height = 0.85,
                    },

                    border = true,

                    borderchars = {
                        "─",
                        "│",
                        "─",
                        "│",
                        "╭",
                        "╮",
                        "╯",
                        "╰",
                    },

                    mappings = {
                        i = {
                            ["<C-j>"] = actions.move_selection_next,
                            ["<C-k>"] = actions.move_selection_previous,

                            ["<C-q>"] = actions.send_to_qflist
                                + actions.open_qflist,

                            ["<Esc>"] = actions.close,
                        },

                        n = {
                            ["j"] = actions.move_selection_next,
                            ["k"] = actions.move_selection_previous,

                            ["q"] = actions.close,
                        },
                    },
                },

                pickers = {
                    find_files = {
                        hidden = true,
                    },

                    live_grep = {
                        only_sort_text = true,
                    },

                    buffers = {
                        sort_mru = true,

                        ignore_current_buffer = false,
                    },
                },
            })

            -- =====================================================
            -- FOREST ANIME COLORS
            -- =====================================================

            local c = require("theme.forest").colors

            vim.api.nvim_set_hl(0, "TelescopeNormal", {
                fg = c.text,
                bg = c.bg_float,
            })

            vim.api.nvim_set_hl(0, "TelescopeBorder", {
                fg = c.green_light,
                bg = c.bg_float,
            })

            vim.api.nvim_set_hl(0, "TelescopePromptNormal", {
                fg = c.white,
                bg = c.forest_dark,
            })

            vim.api.nvim_set_hl(0, "TelescopePromptBorder", {
                fg = c.green,
                bg = c.forest_dark,
            })

            vim.api.nvim_set_hl(0, "TelescopePromptTitle", {
                fg = c.bg,
                bg = c.green,
                bold = true,
            })

            vim.api.nvim_set_hl(0, "TelescopeResultsNormal", {
                fg = c.text,
                bg = c.bg_float,
            })

            vim.api.nvim_set_hl(0, "TelescopeResultsBorder", {
                fg = c.forest_mid,
                bg = c.bg_float,
            })

            vim.api.nvim_set_hl(0, "TelescopePreviewNormal", {
                fg = c.text,
                bg = c.bg,
            })

            vim.api.nvim_set_hl(0, "TelescopePreviewBorder", {
                fg = c.forest_mid,
                bg = c.bg,
            })

            vim.api.nvim_set_hl(0, "TelescopeSelection", {
                fg = c.white,
                bg = c.forest_mid,
                bold = true,
            })

            vim.api.nvim_set_hl(0, "TelescopeSelectionCaret", {
                fg = c.green_light,
                bg = c.forest_mid,
            })

            vim.api.nvim_set_hl(0, "TelescopeMatching", {
                fg = c.yellow,
                bold = true,
            })
        end,
    },
}
