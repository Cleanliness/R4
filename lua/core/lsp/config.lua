local function join_paths(...)
  -- directory separator
  -- https://www.lua.org/manual/5.2/manual.html#pdf-package.config
  local separator = package.config:sub(1, 1)
  return table.concat({...}, separator)
end


--------------------------------------------------

local PY_ROOT_MARKERS = {
  "pyproject.toml",
  "setup.py",
  "requirements.txt"
}

--------------------------------------------------


-- (lsp_config, is_enabled)
local config = {

-- lua
lua_language_server = {true, {
  cmd = { "lua-language-server" },
  filetypes = {'lua'},
  root_markers = { '.luarc.json', '.luarc.jsonc' },
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" }
    }
  }
}},

-- python

-- too unstable rn. breaks with flax.nnx completion
pyrefly = {false, {
  cmd = {
    "pyrefly",
    "lsp",
  },
  filetypes = {"python"},
  root_markers = PY_ROOT_MARKERS,
}},

-- testing a new one
ty = {false, {
  cmd = {
    "ty",
    "server",
  },
  filetypes = {"python"},
  root_markers = PY_ROOT_MARKERS,
}},

-- works but slow
basedpyright = {true, {
  cmd = {
    "basedpyright-langserver",
    "--stdio",
  },
  filetypes = {'python'},
  root_markers = PY_ROOT_MARKERS,
-- https://docs.basedpyright.com/v1.22.1/configuration/language-server-settings
  settings = {
    basedpyright = {
      typeCheckingMode = "basic"
    },
  }
}},

ruff = {true, {
  cmd = {
    "ruff",
    "server",
  },
  filetypes = {'python'},
  root_markers = PY_ROOT_MARKERS,
}},


-- js
tsls = {true, {
  cmd = {
    "vtsls",
    "--stdio"
  },
  filetypes = {'typescript', 'javascript'},
  root_markers = {"package.json", "tsconfig.json", "jsconfig.json"},
}},

-- c
clangd = {true, {
  cmd = { "clangd" },
  filetypes = {'c', 'cpp', 'cuda'},
  root_markers = {"Makefile", "CMakeLists.txt"}
}},

-- rust
rust_analyzer = {true, {
  cmd = { "rust-analyzer" },
  filetypes = {'rust'},
  root_markers = { "Cargo.toml", "rust-project.json" },
}},

}
--------------------------------------------------

local apply_config = function()
  for k, v in pairs(config) do
    local is_enabled = v[1]
    local lsp_conf = v[2]
    vim.lsp.config(k, lsp_conf)

    if is_enabled then
      vim.lsp.enable(k)
    end
  end
end

return {
  apply_config = apply_config,
}


