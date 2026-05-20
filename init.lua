-- Entry point on nvim startup if you forgor

-- Basic settings that independent of plugins
require('core.options')
require('core.colorcolumn')
require('core.clipboard')
require('core.winbar').setup()
require('custom.diagnostic')

------------------------------------------------------
--                   Plugin Setup
------------------------------------------------------
--  NOTE: You can configure plugins after the setup call,
--  as they will be available in your neovim runtime.
--
local gh = 'https://github.com/'

vim.pack.add({
  gh .. 'nvim-lua/plenary.nvim',                    -- telescope dep
  gh .. 'tpope/vim-sleuth',                         -- auto indent
  gh .. 'lewis6991/gitsigns.nvim',
  gh .. "folke/zen-mode.nvim",                      -- vcenter buf

  -- requires config
  gh .. "navarasu/onedark.nvim",
  gh .. "ggml-org/llama.vim",
  {
    src = gh .. 'nvim-telescope/telescope.nvim',
  },
  {
    src = gh .. 'nvim-treesitter/nvim-treesitter',
    version = 'main',
  },
  {
    src = gh .. 'saghen/blink.cmp',
    version = vim.version.range("^1"),
  }
})

------------------------------------------------------
--                     Config
------------------------------------------------------
-- At this point, all plugins are loaded/built
-- and configurable

-- TODO:
require('plugins.lsp').config()
require('plugins.color').config()
require('plugins.telescope').config()
require('plugins.treesitter').config()
require('plugins.blink_cmp').config()


------------------------------------------------------
--                post-config things
------------------------------------------------------
require('core.keymaps')
require('custom.netrw')
require('custom.term')

-- telescope.* not working
require('custom.doc')
require('custom.git')
require('custom.quickfix')
require('custom.gpt')
require('custom.cmp')


-- Highlight on yank
-- See `:help vim.highlight.on_yank()`
local highlight_group = vim.api.nvim_create_augroup('YankHighlight', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.highlight.on_yank()
  end,
  group = highlight_group,
  pattern = '*',
})

