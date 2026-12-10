-- local init_dl_toggle = function ()
--   vim.keymap.set('n', '<leader>ts', function()
--     vim.o.background = vim.o.background == 'light' and 'dark' or 'light'
--   end, { desc = 'Toggle light/dark background' })
-- end

local function onedark_setup()

  require('onedark').setup {
    toggle_style_key = "<leader>ts",
    style = "darker",
    toggle_style_list = {"light", "darker"},
    code_style = {
      comments = 'none',
      keywords = 'none',
      functions = 'none',
      strings = 'none',
      variables = 'none'
    },
  }

  -- Enable theme
  require('onedark').load()
end


local function config()
  -- NOTE: should make sure terminal supports this
  vim.opt.termguicolors = true
  onedark_setup()
end


return {
  config = config
}

