-- =========================================================
--                    DONOSTY KEYMAPS
-- =========================================================

local map = vim.keymap.set

-- Buffer navigation
map("n", "<Tab>", ":BufferLineCycleNext<CR>", {
    silent = true,
})

map("n", "<S-Tab>", ":BufferLineCyclePrev<CR>", {
    silent = true,
})

-- Close current buffer
map("n", "<leader>x", ":bdelete<CR>", {
    silent = true,
})

-- Neo-tree
map("n", "<leader>e", ":Neotree filesystem reveal left<CR>", {
    silent = true,
})

-- =========================================================
-- Telescope
-- =========================================================

local builtin = require("telescope.builtin")

map("n", "<leader>ff", builtin.find_files, {
    desc = "Find files",
})

map("n", "<leader>fg", builtin.live_grep, {
    desc = "Live grep",
})

map("n", "<leader>fb", builtin.buffers, {
    desc = "Find buffers",
})

map("n", "<leader>fh", builtin.help_tags, {
    desc = "Find help",
})
