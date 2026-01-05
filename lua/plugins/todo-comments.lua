--  NOTE: This plugin higlight specific comments.
--  Todo matches on any text that starts with one of your defined keywords (or alt) followed by a colon:
--  HACK:
--  TODO:
--  FIX:
--  BUG:
--  PERF:
--  WARNING:

return {
  "folke/todo-comments.nvim",
  event = "VimEnter",
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = { signs = false },
}
