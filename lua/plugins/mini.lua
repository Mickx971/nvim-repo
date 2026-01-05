return { -- Collection of various small independent plugins/modules
  "echasnovski/mini.nvim",
  config = function()
    -- Better Around/Inside textobjects
    --
    -- Examples:
    --  - va)  - [V]isually select [A]round [)]paren
    --  - yinq - [Y]ank [I]nside [N]ext [']quote
    --  - ci'  - [C]hange [I]nside [']quote
    require("mini.ai").setup({ n_lines = 500 })

    -- Add/delete/replace surroundings (brackets, quotes, etc.)
    --
    -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
    -- - sd'   - [S]urround [D]elete [']quotes
    -- - sr)'  - [S]urround [R]eplace [)] [']
    require("mini.surround").setup()

    require("mini.move").setup({
      mappings = {
        -- Move visual selection in Visual mode. Defaults are Alt (Meta) + hjkl.
        left = "<C-A-e>",
        right = "<C-A-a>",
        down = "<C-A-h>",
        up = "<C-A-t>",
        -- Move current line in Normal mode
        line_left = "<C-A-e>",
        line_right = "<C-A-a>",
        line_down = "<C-A-h>",
        line_up = "<C-A-t>",
      },
      -- Options which control moving behavior
      options = {
        -- Automatically reindent selection during linewise vertical move
        reindent_linewise = true,
      },
    })

    local statusline = require("mini.statusline")

    local function add_padding(string, width)
      local w = vim.fn.strdisplaywidth(string)
      if w < width then
        string = string.rep(" ", width - w) .. string
      end
      return " " .. string
    end

    local function section_slot_right(args)
      return require("dev.buffer-slots").statusline():gsub("%s+$", "")
    end

    statusline.setup({
      use_icons = vim.g.have_nerd_font,
      content = {
        active = function()
          local mode = statusline.section_mode({ trunc_width = 120 })
          local git = statusline.section_git({ trunc_width = 75 })
          local diagnostics = statusline.section_diagnostics({ trunc_width = 75 })
          local filename = statusline.section_filename({ trunc_width = 140 })
          local fileinfo = statusline.section_fileinfo({ trunc_width = 120 })
          local location = statusline.section_location()
          local slot = section_slot_right()

          return statusline.combine_groups({
            { hl = "MiniStatuslineModeNormal", strings = { mode } },
            { hl = "MiniStatuslineDevinfo", strings = { git, diagnostics } },

            "%<", -- truncation point for the left/middle

            { hl = "MiniStatuslineFilename", strings = { filename } },
            { hl = "MiniStatuslineFileinfo", strings = { fileinfo } },

            "%=", -- ← everything after this is right-aligned

            { hl = "MiniStatuslineLocation", strings = { location, slot } },
          })
        end,
      },
    })

    -- Keep your custom location format (extra args are fine; ignored here)
    ---@diagnostic disable-next-line: duplicate-set-field
    statusline.section_location = function()
      return "%2l:%-2v"
    end

    -- ... and there is more!
    --  Check out: https://github.com/echasnovski/mini.nvim
  end,
}
