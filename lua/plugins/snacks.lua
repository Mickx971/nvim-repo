return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    bigfile = { enabled = true },
    dashboard = { enabled = true },
    explorer = { enabled = true },
    indent = {
      enabled = true,
      -- Animates the scope/indent lines
      animate = {
        enabled = false,
      },
      scope = { enabled = true }, -- your scope settings
      chunk = { enabled = true }, -- shares the same animate settings
    },
    quickfile = { enabled = true },
    scope = { enabled = true },
    scroll = { enabled = false },
    statuscolumn = { enabled = true },
    words = { enabled = true },
    -- 1) Global styles (Snacks.win configs)
    styles = {
      float = { border = "rounded" }, -- generic float style
      input = { border = "rounded", title_pos = "center" },
      notification = { border = "rounded" },
    },

    -- 2) Per-module tweaks
    input = { enabled = true, win = { style = "input" } }, -- uses styles.input

    -- All pickers: set borders in the layout spec
    picker = {
      enabled = true,
      layouts = {
        default = {
          layout = {
            border = "rounded", -- outer frame
            {
              box = "vertical",
              { win = "input", border = "rounded" }, -- prompt
              { win = "list", border = "rounded" }, -- results
            },
            { win = "preview", border = "rounded" }, -- preview
          },
        },
      },
    },

    terminal = { enabled = true, win = { position = "float", border = "rounded" } },
    lazygit = { enabled = true, win = { position = "float", border = "rounded" } },

    -- notifier uses floating windows; classic style respects borders from styles.notification
    notifier = { enabled = true, style = "classic" },
  },
}
