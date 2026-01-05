return {
  name = "buffer-slots",
  dir = vim.fn.stdpath("config") .. "/lua/dev/buffer-slots", -- Local plugin
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-tree/nvim-tree.lua", -- Optional, will fallback gracefully
    "goolord/alpha-nvim",
  },
  event = "VeryLazy", -- Load after startup
  config = function()
    local bufferSlots = require("dev.buffer-slots")
    bufferSlots.setup()

    -- Your keymaps
    local keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" }

    -- Jumps & deletes
    for i = 1, 9 do
      vim.keymap.set("n", "<leader>" .. keys[i], function()
        bufferSlots.goto_index(i)
      end, { desc = "Go to buffer slot " .. i, silent = true })

      vim.keymap.set("n", "<leader>d" .. keys[i], function()
        bufferSlots.delete_index(i)
      end, { desc = "Delete buffer slot " .. i, silent = true })
    end

    vim.keymap.set("n", "<leader>" .. keys[10], function()
      bufferSlots.goto_index(10)
    end, { desc = "Go to buffer slot 10", silent = true })

    vim.keymap.set("n", "<leader>d" .. keys[10], function()
      bufferSlots.delete_index(10)
    end, { desc = "Delete buffer slot 10", silent = true })

    -- Current buffer delete
    vim.keymap.set("n", "<leader>db", function()
      bufferSlots.delete_current()
    end, { desc = "Delete current buffer" })
  end,
}
