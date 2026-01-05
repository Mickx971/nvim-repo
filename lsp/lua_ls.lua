return {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = {
        -- tell lua_ls that these are valid globals
        globals = { "vim", "P" },
      },
      workspace = {
        checkThirdParty = false, -- avoid prompts about workspace libs
        library = { vim.env.VIMRUNTIME }, -- optional
      },
      telemetry = { enable = false },
      completion = { callSnippet = "Replace" },
      format = {
        enable = false,
        defaultConfig = {
          indent_style = "space",
          indent_size = "2",
        },
      },
    },
  },
}
