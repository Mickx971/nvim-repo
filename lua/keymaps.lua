-- [[ Basic Keymaps ]]
--  See `:help keymap.set()`

local keymap = vim.keymap

-- Set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = true
keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Diagnostic keymaps
vim.diagnostic.config({ jump = { float = true } })
keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic [E]rror messages" })
keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })
keymap.set("n", "<leader>,", "[", { silent = true })
keymap.set("n", "<leader>;", "]", { silent = true })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- TIP: Disable arrow keys in normal mode
-- keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
-- keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
-- keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
-- keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

-- Navigate list
keymap.set("c", "<A-k>", "<c-p>", { noremap = true, silent = true })
keymap.set("c", "<A-j>", "<c-n>", { noremap = true, silent = true })

-- Navigate
keymap.set({ "n", "v", "x" }, "ù", "^", { noremap = true, silent = true })
keymap.set({ "n", "v", "x" }, "à", "$", { noremap = true, silent = true })

-- increment/decrement numbers
keymap.set("n", "<A-a>", "<C-a>", { desc = "Increment number" }) -- increment
keymap.set("n", "<A-x>", "<C-x>", { desc = "Decrement number" }) -- decrement

-- Yank & Paste to clipboard
keymap.set({ "n", "v", "x" }, "<leader>y", '"+y', { noremap = true, silent = true })
keymap.set({ "n", "v", "x" }, "<leader>yy", '"+yy', { noremap = true, silent = true })
keymap.set({ "n", "v", "x" }, "<leader>Y", '"+Y', { noremap = true, silent = true })
keymap.set({ "n", "v", "x" }, "<leader>yiw", '"+yiw', { noremap = true, silent = true })
keymap.set({ "n", "v", "x" }, '<leader>yi"', '"+yi"', { noremap = true, silent = true })
keymap.set({ "n", "v", "x" }, "<leader>yi'", "\"+yi'", { noremap = true, silent = true })
keymap.set({ "n", "v", "x" }, "<leader>p", '"+p', { noremap = true, silent = true })
keymap.set({ "n", "v", "x" }, "<leader>P", '"+P', { noremap = true, silent = true })
keymap.set({ "n", "v", "x" }, "<leader>yl", '"+^yg_', { noremap = true, silent = true })
keymap.set({ "v" }, "<leader>d", '"+d', { noremap = true, silent = true })

-- Execution
vim.keymap.set("n", "<leader>x", "<cmd>.lua<CR>", { desc = "Execute the current line" })
vim.keymap.set("n", "<leader><leader>x", "<cmd>source %<CR>", { desc = "Execute/source current buffer" })
