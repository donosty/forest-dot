-- =========================================================
--              DONOSTY NVIM - FOREST THEME
-- =========================================================

local M = {}

-- =========================================================
-- PALETTE
-- =========================================================

M.colors = {
    -- Backgrounds
    bg          = "#020806",
    bg_dark     = "#06140C",
    bg_float    = "#08110C",
    bg_visual   = "#123524",

    -- Forest greens
    forest_dark = "#0D2418",
    forest      = "#123524",
    forest_mid  = "#1C5A38",

    -- Bright greens
    green       = "#4FAF68",
    green_light = "#72C96F",

    -- Text
    white       = "#F4FFF5",
    text        = "#D8EFD9",
    muted       = "#8EAD95",

    -- Accent
    yellow      = "#F4D978",

    -- Diagnostics
    red         = "#E06C75",
    orange      = "#DFA65A",
    blue        = "#75A9D6",
    purple      = "#B39DDB",
}

-- =========================================================
-- APPLY COLORS
-- =========================================================

function M.setup()

    local c = M.colors

    -- Reset everything
    vim.cmd("highlight clear")

    if vim.fn.exists("syntax_on") then
        vim.cmd("syntax reset")
    end

    vim.o.termguicolors = true
    vim.g.colors_name = "forest-anime"

    -- -----------------------------------------------------
    -- EDITOR
    -- -----------------------------------------------------

    vim.api.nvim_set_hl(0, "Normal", {
        fg = c.text,
        bg = "NONE",
    })

    vim.api.nvim_set_hl(0, "NormalFloat", {
        fg = c.text,
        bg = "NONE",
    })

    vim.api.nvim_set_hl(0, "FloatBorder", {
        fg = c.green_light,
        bg = c.bg_float,
    })

    vim.api.nvim_set_hl(0, "CursorLine", {
        bg = c.bg_dark,
    })

    vim.api.nvim_set_hl(0, "CursorLineNr", {
        fg = c.green_light,
        bold = true,
    })

    vim.api.nvim_set_hl(0, "LineNr", {
        fg = "#355542",
    })

    vim.api.nvim_set_hl(0, "SignColumn", {
        fg = c.muted,
        bg = "NONE",
    })

    -- -----------------------------------------------------
    -- SELECTION
    -- -----------------------------------------------------

    vim.api.nvim_set_hl(0, "Visual", {
        bg = c.forest,
    })

    vim.api.nvim_set_hl(0, "Search", {
        fg = c.bg,
        bg = c.yellow,
        bold = true,
    })

    vim.api.nvim_set_hl(0, "IncSearch", {
        fg = c.bg,
        bg = c.green_light,
        bold = true,
    })

    -- -----------------------------------------------------
    -- STATUS / UI
    -- -----------------------------------------------------

    vim.api.nvim_set_hl(0, "StatusLine", {
        fg = c.text,
        bg = "NONE",
    })

    vim.api.nvim_set_hl(0, "StatusLineNC", {
        fg = c.muted,
        bg = "NONE",
    })

    vim.api.nvim_set_hl(0, "WinSeparator", {
        fg = c.forest_mid,
        bg = "NONE",
    })

    vim.api.nvim_set_hl(0, "VertSplit", {
        fg = c.forest_mid,
        bg = "NONE",
    })

    -- -----------------------------------------------------
    -- POPUPS
    -- -----------------------------------------------------

    vim.api.nvim_set_hl(0, "Pmenu", {
        fg = c.text,
        bg = c.bg_float,
    })

    vim.api.nvim_set_hl(0, "PmenuSel", {
        fg = c.white,
        bg = c.forest_mid,
        bold = true,
    })

    vim.api.nvim_set_hl(0, "PmenuBorder", {
        fg = c.green_light,
        bg = c.bg_float,
    })

    -- -----------------------------------------------------
    -- COMMENTS
    -- -----------------------------------------------------

    vim.api.nvim_set_hl(0, "Comment", {
        fg = "#557C61",
        italic = true,
    })

    -- -----------------------------------------------------
    -- SYNTAX
    -- -----------------------------------------------------

    vim.api.nvim_set_hl(0, "Constant", {
        fg = c.yellow,
    })

    vim.api.nvim_set_hl(0, "String", {
        fg = "#8FCF91",
    })

    vim.api.nvim_set_hl(0, "Character", {
        fg = "#8FCF91",
    })

    vim.api.nvim_set_hl(0, "Number", {
        fg = "#B8D987",
    })

    vim.api.nvim_set_hl(0, "Boolean", {
        fg = c.yellow,
        bold = true,
    })

    vim.api.nvim_set_hl(0, "Identifier", {
        fg = c.text,
    })

    vim.api.nvim_set_hl(0, "Function", {
        fg = c.green_light,
        bold = true,
    })

    vim.api.nvim_set_hl(0, "Statement", {
        fg = c.green,
        bold = true,
    })

    vim.api.nvim_set_hl(0, "Keyword", {
        fg = c.green_light,
    })

    vim.api.nvim_set_hl(0, "Operator", {
        fg = "#9ACFA3",
    })

    vim.api.nvim_set_hl(0, "Type", {
        fg = "#A9D98C",
    })

    vim.api.nvim_set_hl(0, "Structure", {
        fg = c.green,
    })

    vim.api.nvim_set_hl(0, "PreProc", {
        fg = c.yellow,
    })

    -- -----------------------------------------------------
    -- DIAGNOSTICS
    -- -----------------------------------------------------

    vim.api.nvim_set_hl(0, "DiagnosticError", {
        fg = c.red,
    })

    vim.api.nvim_set_hl(0, "DiagnosticWarn", {
        fg = c.orange,
    })

    vim.api.nvim_set_hl(0, "DiagnosticInfo", {
        fg = c.blue,
    })

    vim.api.nvim_set_hl(0, "DiagnosticHint", {
        fg = c.green_light,
    })

    vim.api.nvim_set_hl(0, "DiagnosticUnderlineError", {
        undercurl = true,
        sp = c.red,
    })

    vim.api.nvim_set_hl(0, "DiagnosticUnderlineWarn", {
        undercurl = true,
        sp = c.orange,
    })

    -- -----------------------------------------------------
    -- GIT
    -- -----------------------------------------------------

    vim.api.nvim_set_hl(0, "GitSignsAdd", {
        fg = c.green_light,
    })

    vim.api.nvim_set_hl(0, "GitSignsChange", {
        fg = c.yellow,
    })

    vim.api.nvim_set_hl(0, "GitSignsDelete", {
        fg = c.red,
    })
end

return M
