-- Per-window bar on top. Takes over what the local statusline used to show
-- (statusline is global, see core/statusline.lua):
--   name, help/preview/modified/readonly flags, scope, E/W counts,
--   position as % through the buffer
-- Hidden in terminals.

local M = {}

local SEP = ' ⟩ '
local MAX_SCOPE = 40

-- treesitter node types that count as a scope, matched as substrings
local SCOPE_KINDS = {
  'function', 'method', 'class', 'struct', 'impl', 'trait',
  'interface', 'enum', 'module', 'namespace',
}
-- ...but only declaration-like nodes, not calls/arguments/etc
local SCOPE_SUFFIXES = { 'definition', 'declaration', 'item', 'specifier', 'statement' }

--------------------------------------------------
--                   Helpers
--------------------------------------------------

local function is_scope(node_type)
  local kind_ok, suffix_ok = false, false
  for _, k in ipairs(SCOPE_KINDS) do
    if node_type:find(k, 1, true) then kind_ok = true break end
  end
  if not kind_ok then return false end
  for _, s in ipairs(SCOPE_SUFFIXES) do
    if node_type:find(s, 1, true) then suffix_ok = true break end
  end
  return suffix_ok
end

-- best-effort name of a scope node across grammars
local function scope_name(node, buf)
  local target = node:field('name')[1]

  -- C/C++: function_definition -> declarator -> ... -> identifier
  if not target then
    local d = node:field('declarator')[1]
    while d and d:field('declarator')[1] do
      d = d:field('declarator')[1]
    end
    target = d
  end

  -- rust impl blocks
  if not target then
    target = node:field('type')[1]
  end

  if not target then return nil end
  local text = vim.treesitter.get_node_text(target, buf)
  return text:match('^[^\n]*')
end

local function ts_scope(win, buf)
  local cursor = vim.api.nvim_win_get_cursor(win)
  local ok, node = pcall(vim.treesitter.get_node, {
    bufnr = buf,
    pos = { cursor[1] - 1, cursor[2] },
    ignore_injections = false,
  })
  if not ok or not node then return '' end

  local names = {}
  while node do
    if is_scope(node:type()) then
      local name = scope_name(node, buf)
      if name and name ~= '' then
        table.insert(names, 1, name)
      end
    end
    node = node:parent()
  end
  if #names == 0 then return '' end

  local text = table.concat(names, SEP)
  if vim.fn.strchars(text) > MAX_SCOPE then
    text = '…' .. vim.fn.strcharpart(text, vim.fn.strchars(text) - MAX_SCOPE + 1)
  end
  return text
end

local function diagnostics(buf)
  local counts = vim.diagnostic.count(buf)
  local parts = {}
  local e = counts[vim.diagnostic.severity.ERROR]
  local w = counts[vim.diagnostic.severity.WARN]
  if e then table.insert(parts, '%#DiagnosticError#E' .. e) end
  if w then table.insert(parts, '%#DiagnosticWarn#W' .. w) end
  if #parts == 0 then return '' end
  return table.concat(parts, ' ') .. '%*'
end

local function escape(s)
  return (s:gsub('%%', '%%%%'))
end

--------------------------------------------------
--                 Construction
--------------------------------------------------

function M.render()
  local win = vim.g.statusline_winid
  if type(win) ~= 'number' or not vim.api.nvim_win_is_valid(win) then
    win = vim.api.nvim_get_current_win()
  end
  local buf = vim.api.nvim_win_get_buf(win)

  local scope = ts_scope(win, buf)
  if scope ~= '' then
    scope = '%#Comment#' .. escape(scope) .. '%*'
  end

  -- left: file + flags, right: scope, diagnostics
  return table.concat({
    ' %f %h%w%m%r',
    '%=',
    scope,
    ' ',
    diagnostics(buf),
    ' %p%% ',
  })
end

local EXPR = "%{%v:lua.require'core.winbar'.render()%}"

local function wants_winbar(win)
  if vim.api.nvim_win_get_config(win).relative ~= '' then
    return false -- floating
  end
  local buf = vim.api.nvim_win_get_buf(win)
  local bt = vim.bo[buf].buftype
  if bt == 'help' then
    return true
  end
  if bt ~= '' then
    return false -- prompt, quickfix, nofile scratch
  end
  return vim.api.nvim_buf_get_name(buf) ~= '' or vim.bo[buf].filetype == 'directory'
end

function M.update(win)
  win = win or vim.api.nvim_get_current_win()
  if not vim.api.nvim_win_is_valid(win) then return end
  local want = wants_winbar(win) and EXPR or ''
  if vim.wo[win].winbar ~= want then
    vim.wo[win].winbar = want
  end
end

function M.setup()
  local group = vim.api.nvim_create_augroup('custom.winbar', { clear = true })

  -- decide per window whether it gets a bar
  vim.api.nvim_create_autocmd({ 'BufWinEnter', 'WinEnter', 'FileType', 'TermOpen', 'BufFilePost' }, {
    group = group,
    callback = function() M.update() end,
  })

  -- winbar isn't redrawn on every cursor move by itself; scope depends on it
  vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI', 'DiagnosticChanged' }, {
    group = group,
    callback = function() vim.cmd.redrawstatus() end,
  })
end

return M
