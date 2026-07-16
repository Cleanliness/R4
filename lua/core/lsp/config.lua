local function join_paths(...)
  -- directory separator
  -- https://www.lua.org/manual/5.2/manual.html#pdf-package.config
  local separator = package.config:sub(1, 1)
  return table.concat({...}, separator)
end


--------------------------------------------------

-- lua
local lua_language_server = {
  cmd = { "lua-language-server" },
  filetypes = {'lua'},
  root_markers = { '.luarc.json', '.luarc.jsonc' },
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" }
    }
  }
}

-- python

-- too unstable rn. breaks with flax.nnx completion
local pyrefly = {
  cmd = {
    "pyrefly",
    "lsp",
  },
  filetypes = {'python'},
  root_markers = { "pyproject.toml", "setup.py", "requirements.txt" },
}

local basedpyright = {
  cmd = {
    "basedpyright-langserver",
    "--stdio",
  },
  filetypes = {'python'},
  root_markers = { "pyproject.toml", "setup.py", "requirements.txt" },
-- https://docs.basedpyright.com/v1.22.1/configuration/language-server-settings
  settings = {
    basedpyright = {
      typeCheckingMode = "basic"
    },
  }
}


-- js
local tsls = {
  cmd = {
    "vtsls",
    "--stdio"
  },
  filetypes = {'typescript', 'javascript'},
  root_markers = {"package.json", "tsconfig.json", "jsconfig.json"},
}

-- c
local clangd = {
  cmd = { "clangd" },
  filetypes = {'c', 'cpp', 'cuda'},
  root_markers = {"Makefile", "CMakeLists.txt"}
}

-- rust
local rust_analyzer = {
  cmd = { "rust-analyzer" },
  filetypes = {'rust'},
  root_markers = { "Cargo.toml", "rust-project.json" },
}

--------------------------------------------------

local active_lsp = {
  pylsp = basedpyright,
  cxxls = clangd,
  luals = lua_language_server,
  rsls  = rust_analyzer
}

--------------------------------------------------

local apply_config = function()
  for k, v in pairs(active_lsp) do
    vim.lsp.config(k, v)
    vim.lsp.enable(k)
  end
end

return {
  apply_config = apply_config,
}

