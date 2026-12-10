-- Builtin directory browser (`:h dir`), replaces netrw as of nvim 0.13.
-- Read-only listing; <CR> open, a vsplit, o split, - parent, R reload.

-- netrw is still loaded by a stub plugin unless disabled. Must be set before
-- plugin/ scripts load, i.e. during init.lua.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local show_hidden = false

-- dirs first, hide dotfiles unless toggled
vim.api.nvim_create_autocmd('User', {
  pattern = 'DirReadPost',
  group = vim.api.nvim_create_augroup('custom.dir', { clear = true }),
  callback = function(args)
    local lines = vim.api.nvim_buf_get_lines(args.buf, 0, -1, true)
    local dirs, files = {}, {}
    for _, name in ipairs(lines) do
      if show_hidden or name:sub(1, 1) ~= '.' then
        table.insert(name:sub(-1) == '/' and dirs or files, name)
      end
    end
    vim.list_extend(dirs, files)
    vim.api.nvim_buf_set_lines(args.buf, 0, -1, true, dirs)
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'directory',
  group = 'custom.dir',
  callback = function(args)
    vim.bo[args.buf].bufhidden = 'delete'
    -- toggle dotfiles (same key as netrw)
    vim.keymap.set('n', 'gh', function()
      show_hidden = not show_hidden
      vim.api.nvim_feedkeys(vim.keycode('<Plug>(nvim-dir-reload)'), 'm', false)
    end, { buffer = args.buf, desc = 'Toggle hidden files' })
  end,
})

-- open parent directory from any buffer
vim.keymap.set('n', '-', '<Plug>(nvim-dir-up)', { desc = 'Open parent directory' })

--------------------------------------------------
--       netrw-style :Explore family
--------------------------------------------------

-- dir arg, else the current file's directory, else cwd
local function target(arg)
  if arg ~= '' then
    return vim.fn.fnamemodify(vim.fn.expand(arg), ':p')
  end
  local name = vim.api.nvim_buf_get_name(0)
  if vim.bo.filetype == 'directory' then
    return name
  end
  if name ~= '' and vim.bo.buftype == '' then
    return vim.fs.dirname(name)
  end
  return vim.fn.getcwd()
end

-- {cmd, bang-cmd} used to open the listing
local explore = {
  Explore  = { 'edit', 'edit' },
  Hexplore = { 'rightbelow split', 'leftabove split' },
  Sexplore = { 'rightbelow split', 'leftabove vsplit' },
  Vexplore = { 'leftabove vsplit', 'rightbelow vsplit' },
  Texplore = { 'tabedit', 'tabedit' },
  Lexplore = { 'topleft vsplit', 'botright vsplit' },
}

for name, cmds in pairs(explore) do
  vim.api.nvim_create_user_command(name, function(opts)
    vim.cmd(cmds[opts.bang and 2 or 1] .. ' ' .. vim.fn.fnameescape(target(opts.args)))
    if name == 'Lexplore' then
      vim.cmd('vertical resize ' .. math.floor(vim.o.columns * 0.25))
    end
  end, { nargs = '?', bang = true, complete = 'dir', desc = 'Open dir listing (netrw-style)' })
end
