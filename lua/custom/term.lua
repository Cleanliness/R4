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

-- open terminal in horizontal split, `ratio` of the screen height
local function hsplit_term(ratio)
  return function(opts)
    local pos = opts.bang and 'leftabove split' or 'split'
    vim.cmd(pos .. ' | resize ' .. math.floor(vim.o.lines * ratio) .. ' | terminal ' .. opts.args)
    vim.cmd('startinsert')
  end
end

-- short horizontal terminal
vim.api.nvim_create_user_command('Herm', hsplit_term(0.25), { nargs = '*', bang = true })
-- half-height horizontal terminal
vim.api.nvim_create_user_command('Harm', hsplit_term(0.5), { nargs = '*', bang = true })

-- open terminal in a new tab
vim.api.nvim_create_user_command('Tarm', function(opts)
  vim.cmd('tabnew | terminal ' .. opts.args)
  vim.cmd('startinsert')
end, { nargs = '*', bang = true })

