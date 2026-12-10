-- glue for treesitter api already in nvim (vim.treesitter)
-- ST-aware features
--    syntax highlighting, linting
--    folding, indenting, etc.
-- check w/ `:InspectTree`


-- The most basic languages we want to support
-- NOTE: Some TreeSitter parsers depend on others to work properly
local lang_base = {
  "c",
  "lua",
  "vim",
  "vimdoc",
  "cpp",
  "cuda",
  "python",
  "typescript",
  "markdown",
}

local config = function()
  -- treesitter cli guard
  if vim.fn.executable('tree-sitter') == 0 then
    return
  end
  local ts = require('nvim-treesitter')
  ts.install(lang_base)
end

--------------------------------------------------

-- https://github.com/nvim-treesitter/nvim-treesitter/discussions/7901
return {
  config = config
}

