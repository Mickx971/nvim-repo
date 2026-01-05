-- somewhere after your colorscheme (e.g. in its config or a ColorScheme autocmd)
local set = vim.api.nvim_set_hl

-- Body & border colors for WARN notifications
set(0, "SnacksNotifierBorderWarn", { fg = "#BF9067" }) -- border line
set(0, "SnacksNotifierIconWarn", { fg = "#BF9067" })
set(0, "SnacksNotifierTitleWarn", { fg = "#BF9067", bold = true })
