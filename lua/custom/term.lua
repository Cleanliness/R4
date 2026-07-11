-- NOTE: called post-config. All plugins ready to use

--------------------------------------------------
--              Auto commands
--------------------------------------------------

-- terminal buffer options
vim.api.nvim_create_autocmd({"TermOpen"}, {
  callback = function(args)
    -- appearance
    vim.wo.number = false
    vim.wo.relativenumber = false
    vim.wo.signcolumn = "no"
  end,
})

--------------------------------------------
--             User Commands
--------------------------------------------
-- vert/horiz terminal shortcuts with bang support
-- and arg forwarding

-- open terminal in vertical split
vim.api.nvim_create_user_command('Verm', function(opts)
  local pos = opts.bang and 'leftabove vsplit' or 'vsplit'
  vim.cmd(pos .. ' | terminal ' .. opts.args)
  vim.cmd('startinsert')
end, { nargs = '*', bang = true })

-- open terminal in horizontal split
vim.api.nvim_create_user_command('Herm', function(opts)
  local pos = opts.bang and 'leftabove split' or 'split'
  vim.cmd(pos .. ' | resize ' .. math.floor(vim.o.lines * 0.25) .. ' | terminal ' .. opts.args)
  vim.cmd('startinsert')
end, { nargs = '*', bang = true })

-- open terminal in a new tab
vim.api.nvim_create_user_command('Tarm', function(opts)
  vim.cmd('tabnew | terminal ' .. opts.args)
  vim.cmd('startinsert')
end, { nargs = '*', bang = true })

