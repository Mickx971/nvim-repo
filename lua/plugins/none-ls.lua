return {
  "nvimtools/none-ls.nvim",
  config = function()
    local null_ls = require("null-ls")
    local augroup = vim.api.nvim_create_augroup("LspFormatting", {})
    null_ls.setup({
      sources = {
        -- Lua formatting
        null_ls.builtins.formatting.stylua.with({
          extra_args = { "--indent-type", "Spaces", "--indent-width", "2" },
        }),

        -- Go
        null_ls.builtins.formatting.gofumpt,
        null_ls.builtins.formatting.goimports,
        null_ls.builtins.formatting.golines,
        null_ls.builtins.code_actions.gomodifytags,
        null_ls.builtins.code_actions.impl,

        -- JavaScript/TypeScript
        null_ls.builtins.formatting.biome.with({
          extra_args = {
            "--json-formatter-indent-style",
            "space",
            "--json-formatter-indent-width",
            "2",
          },
        }),

        -- Python
        -- null_ls.builtins.diagnostics.pylint,
        null_ls.builtins.formatting.isort,
        null_ls.builtins.formatting.black,

        -- YAML
        null_ls.builtins.formatting.yamlfmt.with({
          extra_args = {
            "--formatter",
            "retain_line_breaks=true",
            "--formatter",
            "retain_line_breaks_single=true",
            "--formatter",
            "scan_folded_as_literal=true",
          },
        }),

        -- Docker
        null_ls.builtins.diagnostics.hadolint,

        -- Terraform
        null_ls.builtins.formatting.terraform_fmt,

        -- Bash
        null_ls.builtins.formatting.shfmt,

        -- Nix
        null_ls.builtins.formatting.alejandra,

        -- Nix
        null_ls.builtins.formatting.alejandra,

        -- Other
        null_ls.builtins.code_actions.refactoring,
        null_ls.builtins.formatting.packer,
      },
      on_attach = function(client, bufnr)
        if client.supports_method("textDocument/formatting") then
          vim.api.nvim_clear_autocmds({
            group = augroup,
            buffer = bufnr,
          })
          vim.api.nvim_create_autocmd("BufWritePre", {
            group = augroup,
            buffer = bufnr,
            callback = function()
              vim.lsp.buf.format({ bufnr = bufnr })
            end,
          })
        end
      end,
    })
    vim.keymap.set("n", "<leader>f", vim.lsp.buf.format, { desc = "[F]ormat Buffer" })
  end,
}
