local util = require("lspconfig.util")

-- Path to your wrapper script that invokes Bazel’s gopackagesdriver
local gopackagesdriver = vim.fn.stdpath("config") .. "/scripts/gopackagesdriver.sh"

return {
  -- use the normal gopls binary
  cmd = { "gopls" },
  filetypes = { "go", "gomod", "gowork", "gotmpl" },
  root_dir = util.root_pattern("MODULE.bazel", "go.work", "go.mod", ".git"),
  settings = {
    gopls = {
      -- tell gopls (via Go’s packages.Load) to use Bazel
      env = {
        GOPACKAGESDRIVER = gopackagesdriver,
      },
      -- skip indexing Bazel output dirs
      directoryFilters = {
        "-bazel-bin",
        "-bazel-out",
        "-bazel-testlogs",
        "-bazel-yevool",
      },
      -- your usual extras
      completeUnimported = true,
      gofumpt = true,
      usePlaceholders = true,
      analyses = {
        unusedparams = true,
      },
    },
  },
}
