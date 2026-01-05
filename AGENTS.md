# Neovim Configuration Agent Guidelines

## Test Commands
- Run single test: `nvim --headless -c "lua require('neotest').run.run()" -c "qa"`
- Run test file: `nvim --headless -c "lua require('neotest').run.run(vim.fn.expand('%'))" -c "qa"`  
- Run all tests: `nvim --headless -c "lua require('neotest').run.run(vim.fn.getcwd())" -c "qa"`

## Code Style
- **Indentation**: 2 spaces, no tabs (`expandtab=true, shiftwidth=2`)
- **Line length**: No wrap (`wrap=false`)
- **Imports**: Use `require()` at top of files, group by type (builtin, plugins, local)
- **Variables**: Use snake_case for variables, PascalCase for constructors
- **Comments**: Use `--` for single line, `--[[ ]]` for blocks
- **Quotes**: Use double quotes for strings consistently
- **Table formatting**: Align values, trailing commas for multi-line tables

## File Structure
- Main config in `init.lua`, modules in `lua/` directory
- Plugins in `lua/plugins/` with one plugin per file
- LSP configs in `lsp/` and `lua/lspservers.lua`
- Use descriptive filenames matching plugin names

## Error Handling
- Use `pcall()` for unsafe operations that might fail
- Check for plugin availability before calling plugin functions
- Use vim.notify() for user-facing messages