-- :h ins-completion

local fitm = require('custom.gpt.lm_man')

local function get_text_around_cursor()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  row = row-1 -- buf_get_lines uses 0 indexing!!!

  local line = vim.api.nvim_get_current_line()
  local line_before = string.sub(line, 1, col)
  local line_after = string.sub(line, col + 1)

  -- [0, row) and (row, -1]
  local before = vim.api.nvim_buf_get_lines(0, 0, row, false)
  local after = vim.api.nvim_buf_get_lines(0, row+1, -1, false)

  table.insert(before, line_before)
  table.insert(after, 1, line_after)

  before = table.concat(before, "\n")
  after = table.concat(after, "\n")

  return before, after, lb, la
end


local function fitm_comp()
  local col = vim.fn.col('.')
  local pre, suf, lb, la = get_text_around_cursor()

  -- TODO: protect language model call?
  local lm_completion = fitm.request_fitm_completion(pre, suf)

  if lm_completion == nil then
    return
  end

  local comps = {
    { word = lm_completion, menu="[llm]" },
    { word = "foo", menu="duct tape"}
  }

  -- display in window
  vim.fn.complete(col, comps)
end

-- trigger completion
vim.keymap.set('i', '<C-x><C-a>', fitm_comp, {desc = "language model completion"})

