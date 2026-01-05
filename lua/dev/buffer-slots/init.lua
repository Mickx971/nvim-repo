-- lua/buffer-slots/init.lua
local M = {}

-- ==== Dependencies (loaded lazily) ==========================================
local api = vim.api
local fn = vim.fn

local ok_telescope, _ = pcall(require, "telescope")
if not ok_telescope then
  vim.notify("Telescope is required for buffer picking", vim.log.levels.ERROR)
  return
end

local actions = require("telescope.actions")
local action_set = require("telescope.actions.set")
local state = require("telescope.actions.state")
local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values

local ok_alpha, alpha = pcall(require, "alpha")
if not ok_alpha then
  vim.notify("Alpha is required for buffer picking", vim.log.levels.ERROR)
  return
end

-- ==== State =================================================================
local slots = {} -- Array of buffer numbers in stable order
local bufnr_to_index = {} -- Map from buffer number to slot index

-- ==== Helpers ===============================================================
local function is_valid_buffer(bufnr)
  return bufnr > 0 and api.nvim_buf_is_valid(bufnr) and fn.buflisted(bufnr) == 1 and vim.bo[bufnr].buftype == ""
end

local function rebuild_indices()
  bufnr_to_index = {}
  for i, bufnr in ipairs(slots) do
    bufnr_to_index[bufnr] = i
  end
end

local function cleanup_slots()
  -- Remove invalid buffers and rebuild indices
  local new_slots = {}
  for _, bufnr in ipairs(slots) do
    if is_valid_buffer(bufnr) then
      table.insert(new_slots, bufnr)
    end
  end
  slots = new_slots
  rebuild_indices()
end

local function add_buffer(bufnr)
  if is_valid_buffer(bufnr) and not bufnr_to_index[bufnr] then
    table.insert(slots, bufnr)
    bufnr_to_index[bufnr] = #slots
  end
end

local function remove_buffer(bufnr)
  local index = bufnr_to_index[bufnr]
  if not index then
    return
  end

  table.remove(slots, index)
  rebuild_indices()
end

local function delete_buffer(bufnr)
  local modified = vim.api.nvim_get_option_value("modified", { buf = bufnr })

  if modified then
    vim.notify("Buffer has unsaved changes", vim.log.levels.ERROR)
    return
  end

  local index = bufnr_to_index[bufnr]
  if not index then
    return nil
  end

  -- Remove from our state first
  table.remove(slots, index)
  rebuild_indices()

  local new_index = math.min(#slots, index)

  for _, win in ipairs(api.nvim_list_wins()) do
    if api.nvim_win_is_valid(win) and api.nvim_win_get_buf(win) == bufnr then
      if new_index > 0 then
        api.nvim_win_set_buf(win, slots[new_index])
      else
        local scratch = api.nvim_create_buf(false, true) -- unlisted, scratch (nofile)
        api.nvim_win_set_buf(win, scratch)
      end
    end
  end

  -- Now actually delete (synchronously)
  local ok, err = pcall(api.nvim_buf_delete, bufnr, { force = false })
  if not ok then
    vim.notify(("Could not delete buffer %d: %s"):format(bufnr, tostring(err)), vim.log.levels.ERROR)
  end

  return new_index
end

local function get_entries()
  cleanup_slots()
  local entries = {}

  for i, bufnr in ipairs(slots) do
    local path = api.nvim_buf_get_name(bufnr)
    local name = path ~= "" and fn.fnamemodify(path, ":t") or "[No Name]"

    table.insert(entries, {
      value = bufnr,
      ordinal = name .. " " .. path,
      display = string.format("[%d] %s", i, vim.fn.fnamemodify(path, ":~:.")),
      bufnr = bufnr,
      index = i,
      path = path,
      filetype = vim.bo[bufnr].filetype,
    })
  end

  return entries
end

local get_current_buf_index = function()
  local current_bufnr = api.nvim_get_current_buf()
  return bufnr_to_index[current_bufnr]
end

local function refresh_picker(prompt_bufnr)
  local picker = state.get_current_picker(prompt_bufnr)
  if picker then
    picker:refresh(
      finders.new_table({
        results = get_entries(),
        entry_maker = function(e)
          return e
        end,
      }),
      { reset_prompt = false }
    )
  end
end

local function move_buffer(prompt_bufnr, offset)
  local selected = state.get_selected_entry()
  if not selected then
    return
  end

  local index = bufnr_to_index[selected.bufnr]
  if not index then
    return
  end

  local newIndex = ((index - 1 + offset) % #slots) + 1
  slots[index], slots[newIndex] = slots[newIndex], slots[index]

  rebuild_indices()
  vim.schedule(function()
    action_set.shift_selection(prompt_bufnr, index - newIndex)
    refresh_picker(prompt_bufnr)
  end)
end

local function delete_selected(prompt_bufnr)
  local selected = state.get_selected_entry()
  if not selected then
    return
  end

  local new_index = delete_buffer(selected.bufnr)

  if new_index == 0 then
    actions.close(prompt_bufnr)
    -- no buffers left: close picker and show Alpha (or your fallback)
    vim.schedule(function()
      local keep = api.nvim_get_current_win()
      for _, w in ipairs(api.nvim_tabpage_list_wins(0)) do
        if w ~= keep then
          api.nvim_win_close(w, true)
        end
      end
      alpha.start()
    end)
    return
  end

  -- otherwise, refresh picker
  refresh_picker(prompt_bufnr)
end

local function set_picker_strategy(prompt_bufnr, strategy)
  local picker = state.get_current_picker(prompt_bufnr)
  if picker.selection_strategy ~= strategy then
    vim.notify("Selection strategy: " .. strategy, vim.log.levels.INFO)
  end
  picker.selection_strategy = strategy
end

local function set_picker_mapping(prompt_bufnr, map)
  map("i", "<C-f>", function()
    local picker = state.get_current_picker(prompt_bufnr)
    if picker.selection_strategy == "closest" then
      set_picker_strategy(prompt_bufnr, "row")
    else
      set_picker_strategy(prompt_bufnr, "closest")
    end
  end)

  map("i", "<C-d>", function()
    set_picker_strategy(prompt_bufnr, "row")
    delete_selected(prompt_bufnr)
  end)

  map("i", "<C-A-j>", function()
    set_picker_strategy(prompt_bufnr, "row")
    move_buffer(prompt_bufnr, -1)
  end)

  map("i", "<C-A-k>", function()
    set_picker_strategy(prompt_bufnr, "row")
    move_buffer(prompt_bufnr, 1)
  end)

  -- Default action: switch to selected buffer
  actions.select_default:replace(function()
    local selected = state.get_selected_entry()
    actions.close(prompt_bufnr)
    if selected and is_valid_buffer(selected.bufnr) then
      vim.cmd.buffer(selected.bufnr)
    end
  end)

  -- Delete mappings
  return true
end

-- ==== Public API ============================================================
function M.goto_index(index)
  cleanup_slots()
  local bufnr = slots[index]
  if bufnr and is_valid_buffer(bufnr) then
    vim.cmd.buffer(bufnr)
  else
    vim.notify("No buffer in slot " .. index, vim.log.levels.WARN)
  end
end

function M.delete_index(index)
  cleanup_slots()
  local bufnr = slots[index]
  if not bufnr then
    vim.notify("No buffer in slot " .. index, vim.log.levels.WARN)
    return
  end

  delete_buffer(bufnr)
end

function M.delete_current()
  local current_index = get_current_buf_index()
  M.delete_index(current_index)
end

function M.statusline()
  cleanup_slots()
  local index = get_current_buf_index()

  if index then
    return string.format("[%d/%d] ", index, #slots)
  else
    return ""
  end
end

function M.pick(opts)
  opts = opts or {}

  local entries = get_entries()

  if #entries == 0 then
    vim.notify("No buffers available", vim.log.levels.INFO)
    return
  end

  pickers
    .new(opts, {
      prompt_title = "Buffer Slots",
      finder = finders.new_table({
        results = entries,
        entry_maker = function(entry)
          return entry
        end,
      }),
      sorter = conf.generic_sorter(opts),
      previewer = conf.file_previewer(opts),
      selection_strategy = "closest",
      attach_mappings = set_picker_mapping,
    })
    :find()
end

-- ==== Setup =================================================================
function M.setup(opts)
  opts = opts or {}

  -- Initialize with current buffers
  for _, bufnr in ipairs(api.nvim_list_bufs()) do
    if is_valid_buffer(bufnr) then
      add_buffer(bufnr)
    end
  end

  local augroup = api.nvim_create_augroup("BufferSlots", { clear = true })

  -- Add new buffers when they're created/entered
  api.nvim_create_autocmd({ "BufEnter", "BufWinEnter", "BufReadPost", "BufNewFile" }, {
    group = augroup,
    callback = function(event)
      add_buffer(event.buf)
    end,
  })

  -- Remove buffers when they're deleted
  api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
    group = augroup,
    callback = function(event)
      remove_buffer(event.buf)
    end,
  })
end

return M
