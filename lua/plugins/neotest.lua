return {
  "nvim-neotest/neotest",
  dependencies = {
    "nvim-neotest/nvim-nio",
    "nvim-lua/plenary.nvim",
    "antoinemadec/FixCursorHold.nvim",
    "nvim-treesitter/nvim-treesitter",
    "nvim-neotest/neotest-plenary",
    "nvim-neotest/neotest-go",
    "nvim-neotest/neotest-python",
    "nvim-neotest/neotest-jest",
  },
  config = function()
    ---@diagnostic disable-next-line: missing-fields
    require("neotest").setup({
      adapters = {
        require("neotest-plenary"),
        require("neotest-go"),
        require("neotest-python"),
        require("neotest-jest"),
      },
    })

    -- Close Neotest (summary, output panel, output floats) whenever you enter a different buffer
    vim.api.nvim_create_autocmd("BufEnter", {
      callback = function(args)
        -- Only act when entering a "normal" buffer (skip terminals, help, etc.)
        if vim.bo[args.buf].buftype ~= "" then
          return
        end
        if tostring(vim.bo[args.buf].filetype):match("^neotest") then
          return
        end

        -- Close known neotest windows
        for _, win in ipairs(vim.api.nvim_list_wins()) do
          local buf = vim.api.nvim_win_get_buf(win)
          local ft = vim.bo[buf].filetype
          if ft == "neotest-summary" or ft == "neotest-output-panel" or ft == "neotest-output" then
            pcall(vim.api.nvim_win_close, win, true)
          end
        end

        -- Also call Neotest’s helpers (safe even if already closed)
        local ok, neotest = pcall(require, "neotest")
        if ok then
          pcall(neotest.summary.close)
          pcall(neotest.output_panel.close)
        end
      end,
    })
  end,
  keys = {
    -- Test execution (using 't' prefix like vim-test)
    {
      "<leader>tt",
      function()
        vim.cmd("silent! noautocmd update")
        require("neotest").run.run()
      end,
      desc = "Run nearest test",
    },
    {
      "<leader>t",
      function()
        vim.cmd("silent! noautocmd update")
        require("neotest").run.run(vim.fn.expand("%"))
      end,
      desc = "Run test file",
    },
    {
      "<leader>ta",
      function()
        require("neotest").run.run(vim.fn.getcwd())
      end,
      desc = "Run all tests",
    },
    {
      "<leader>tl",
      function()
        require("neotest").run.run_last()
      end,
      desc = "Run last test",
    },

    -- Debug
    {
      "<leader>td",
      function()
        require("neotest").run.run({ strategy = "dap", suite = false })
      end,
      desc = "Debug nearest test",
    },
    {
      "<leader>tD",
      function()
        require("neotest").run.run({ vim.fn.expand("%"), strategy = "dap", suite = false })
      end,
      desc = "Debug test file",
    },

    -- Test output and UI (using 'to' prefix)
    {
      "<leader>to",
      function()
        require("neotest").output.open({ enter = true })
      end,
      desc = "Open test output",
    },
    {
      "<leader>tO",
      function()
        require("neotest").output_panel.toggle()
      end,
      desc = "Toggle output panel",
    },
    {
      "<leader>ts",
      function()
        require("neotest").summary.toggle()
      end,
      desc = "Toggle test summary",
    },

    -- Test watching (using 'tw' prefix)
    {
      "<leader>tw",
      function()
        require("neotest").watch.toggle(vim.fn.expand("%"))
      end,
      desc = "Watch test file",
    },
    {
      "<leader>tW",
      function()
        require("neotest").watch.toggle(vim.fn.getcwd())
      end,
      desc = "Watch all tests",
    },

    -- Navigation (using '[' and ']' like other vim conventions)
    {
      "]t",
      function()
        require("neotest").jump.next({ status = "failed" })
      end,
      desc = "Jump to next failed test",
    },
    {
      "[t",
      function()
        require("neotest").jump.prev({ status = "failed" })
      end,
      desc = "Jump to prev failed test",
    },

    -- Alternative common keybinds (some users prefer these)
    {
      "<leader>tn",
      function()
        require("neotest").run.run()
      end,
      desc = "Run nearest test",
    },
    {
      "<leader>tr",
      function()
        require("neotest").run.run_last()
      end,
      desc = "Repeat last test",
    },
    {
      "<leader>tc",
      function()
        require("neotest").run.stop()
      end,
      desc = "Cancel test run",
    },
  },
}
