-- Fuzzy Finder (files, lsp, etc)
------------------------------------------------------
--                    Utility
------------------------------------------------------

-- search working directory
local search_wdir = function()
  local builtin = require('telescope.builtin')
  builtin.live_grep()
end

-- search current buffer
local search_curr_buf = function()
  local builtin = require('telescope.builtin')
  builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
    previewer = true,
  })
end

-- search files in cwd
local search_files = function()
  require('telescope.builtin').find_files()
end

local search_files_raw = function()
  require('telescope.builtin').find_files({
    hidden=true,
    no_ignore=true,
    -- no_ignore_parent=true,
  })
end

-- search open buffers
local search_buffers = function()
  require('telescope.builtin').buffers()
end

-- picker for lsp references
local search_references = function()
  require('telescope.builtin').lsp_references()
end

------------------------------------------------------
--                    Config
------------------------------------------------------
local config = function()
  local tele = require('telescope')
  local actions = require('telescope.actions')
  local builtin = require('telescope.builtin')

  tele.setup {
    defaults = {
      theme = "center",

      mappings = {
        i = {
          ['<C-u>'] = false,
          ['<C-d>'] = false,
        },
        n = {
          ['<C-x>'] = false,
          ['<C-v>'] = false,
          ['<C-t>'] = false,
          ['<S-x>'] = actions.select_horizontal,
          ['<S-v>'] = actions.select_vertical,
          ['<S-t>'] = actions.select_tab,
        },
      },
    },

    pickers = {
      git_status = {
        initial_mode = "normal",
      }
    }
  }

  -- picker keymaps
  vim.keymap.set('n', '<leader>g', search_wdir, {desc = 'Live grep in working directory'})
  vim.keymap.set('n', '<leader>f', search_files, {desc = 'Search all files in working dir'})
  vim.keymap.set('n', '<leader>F', search_files_raw, {desc = 'Search git tracked files in working dir'})
  vim.keymap.set('n', '<leader>/', search_curr_buf, {desc = '[/] Fuzzily search in current buffer'})
  vim.keymap.set('n', '<leader>b', search_buffers, {desc = 'Search all buffers'})
  vim.keymap.set('n', '<leader>r', search_references, {desc = 'Search all lsp references'})
  vim.keymap.set('n', '<leader><space>', builtin.resume, {desc = 'Resume last search'})

end

------------------------------------------------------

return {
  config = config
}
