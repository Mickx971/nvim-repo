-- Set up minimal Neovim environment for testing
vim.opt.runtimepath:append(vim.fn.getcwd())

-- Set a flag to indicate we're in test mode
vim.g.in_test_mode = true

-- Only load essential test dependencies
require("plenary.busted") -- enable busted-style describe/it
require("luassert")

P = function(...)
  local out = {}
  for i = 1, select("#", ...) do
    out[#out + 1] = vim.inspect(select(i, ...))
  end
  print(table.concat(out, "\n"))
  return ...
end
