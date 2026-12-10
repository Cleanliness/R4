-- Global statusline (laststatus=3). Per-window info lives in the winbar.
--   mode char | git branch                          lsp

local M = {}

local function mode()
  return vim.api.nvim_get_mode().mode:sub(1, 1):upper()
end

local function branch()
  local head = vim.b.gitsigns_head
  if not head or head == '' then return '' end
  return ' ' .. head
end

-- prefer a client that does navigation (filters out linters like ruff)
local function lsp()
  local clients = vim.lsp.get_clients({ bufnr = 0 })
  if #clients == 0 then return '' end
  local main = clients[1]
  for _, c in ipairs(clients) do
    if c:supports_method('textDocument/definition') then
      main = c
      break
    end
  end
  local extra = #clients > 1 and (' +' .. (#clients - 1)) or ''
  return main.name .. extra
end

function M.render()
  return table.concat({
    ' ', mode(), ' ', branch(),
    '%=',
    lsp(), ' ',
  })
end

function M.setup()
  vim.o.laststatus = 3
  vim.o.statusline = "%{%v:lua.require'core.statusline'.render()%}"

  -- mode changes don't redraw the statusline on their own
  vim.api.nvim_create_autocmd({ 'ModeChanged', 'LspAttach', 'LspDetach' }, {
    group = vim.api.nvim_create_augroup('custom.statusline', { clear = true }),
    callback = function() vim.cmd.redrawstatus() end,
  })
end

return M
