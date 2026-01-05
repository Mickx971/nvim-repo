return {
  "olimorris/onedarkpro.nvim",
  priority = 1000,
  init = function()
    vim.cmd("colorscheme onedark")
    -- You can configure highlights by doing something like:
    vim.cmd.hi("Comment gui=none")
  end,
  opts = {
    colors = {
      onedark = { bg = "#1d2021" },
      cursorline = "#2b2e2f",
    },
    options = {
      -- highlight_inactive_windows = true,
      cursorline = true,
      transparency = true,
    },
    highlights = {},
  },
}
