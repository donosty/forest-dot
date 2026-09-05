return {
    {
        "akinsho/bufferline.nvim",

        version = "*",

        dependencies = {
            "nvim-tree/nvim-web-devicons",
        },

        config = function()
            local c = require("theme.forest").colors

            require("bufferline").setup({
                options = {
                    mode = "buffers",

                    numbers = "none",

                    close_command = "bdelete! %d",
                    right_mouse_command = "bdelete! %d",

                    left_mouse_command = "buffer %d",
                    middle_mouse_command = nil,

                    indicator = {
                        icon = "▎",
                        style = "icon",
                    },

                    buffer_close_icon = "󰅖",
                    modified_icon = "●",
                    close_icon = "󰅖",
                    left_trunc_marker = "",
                    right_trunc_marker = "",

                    max_name_length = 25,
                    max_prefix_length = 15,

                    tab_size = 18,

                    diagnostics = "nvim_lsp",

                    diagnostics_indicator = function(_, _, diagnostics_dict)
                        local s = ""

                        for e, n in pairs(diagnostics_dict) do
                            local sym = e == "error"
                                and " "
                                or e == "warning"
                                and " "
                                or " "

                            s = s .. n .. sym
                        end

                        return s
                    end,

                    offsets = {},

                    color_icons = true,

                    show_buffer_icons = true,
                    show_buffer_close_icons = true,
                    show_close_icon = true,
                    show_tab_indicators = true,

                    persist_buffer_sort = true,

                    separator_style = {
                        "│",
                        "│",
                    },

                    enforce_regular_tabs = false,

                    always_show_bufferline = true,

                    hover = {
                        enabled = true,
                        delay = 200,
                        reveal = {
                            "close",
                        },
                    },

                    sort_by = "insert_after_current",
                },

                highlights = {
                    fill = {
                        fg = c.muted,
                        bg = c.bg,
                    },

                    background = {
                        fg = c.muted,
                        bg = c.bg,
                    },

                    buffer_visible = {
                        fg = c.muted,
                        bg = c.bg,
                    },

                    buffer_selected = {
                        fg = c.white,
                        bg = c.forest_dark,
                        bold = true,
                        italic = false,
                    },

                    close_button = {
                        fg = c.muted,
                        bg = c.bg,
                    },

                    close_button_visible = {
                        fg = c.muted,
                        bg = c.bg,
                    },

                    close_button_selected = {
                        fg = c.green_light,
                        bg = c.forest_dark,
                    },

                    separator = {
                        fg = c.forest_mid,
                        bg = c.bg,
                    },

                    separator_visible = {
                        fg = c.forest_mid,
                        bg = c.bg,
                    },

                    separator_selected = {
                        fg = c.green_light,
                        bg = c.forest_dark,
                    },

                    indicator_visible = {
                        fg = c.forest_mid,
                        bg = c.bg,
                    },

                    indicator_selected = {
                        fg = c.green_light,
                        bg = c.forest_dark,
                    },

                    modified = {
                        fg = c.yellow,
                        bg = c.bg,
                    },

                    modified_visible = {
                        fg = c.yellow,
                        bg = c.bg,
                    },

                    modified_selected = {
                        fg = c.yellow,
                        bg = c.forest_dark,
                    },

                    duplicate = {
                        fg = c.muted,
                        bg = c.bg,
                    },

                    duplicate_visible = {
                        fg = c.muted,
                        bg = c.bg,
                    },

                    duplicate_selected = {
                        fg = c.green_light,
                        bg = c.forest_dark,
                        bold = true,
                        italic = false,
                    },
                },
            })
        end,
    },
}
