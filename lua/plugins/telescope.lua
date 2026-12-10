-- Fuzzy Finder (files, lsp, etc)
------------------------------------------------------
--                    Utility
------------------------------------------------------

-- search working directory
local function search_wdir()
  local builtin = require('telescope.builtin')
  builtin.live_grep()
end

-- search current buffer
local function search_curr_buf()
  local builtin = require('telescope.builtin')

  builtin.current_buffer_fuzzy_find({
    previewer = true,
    layout_strategy = "vertical",
    layout_config = {
      width = 0.80,
      height = 0.90,
      preview_height = 0.55
    },
  })
end

-- map of cwd-relative path -> highlight group, from `git status`.
-- Empty when not in a git repo.
local function git_status_hl()
  local cwd = vim.uv.cwd()
  local prefix = vim.system({ 'git', 'rev-parse', '--show-prefix' }, { cwd = cwd, text = true }):wait()
  if prefix.code ~= 0 then
    return {}
  end
  prefix = vim.trim(prefix.stdout)

  local res = vim.system({ 'git', 'status', '--porcelain=v1', '-z', '--untracked-files=all' },
    { cwd = cwd, text = true }):wait()
  if res.code ~= 0 then
    return {}
  end

  -- untracked gets its own group so it differs from staged-new files.
  -- `default` so a colorscheme/user definition wins; re-set since
  -- :colorscheme clears it.
  vim.api.nvim_set_hl(0, 'GitFileUntracked', { link = 'Special', default = true })

  local map = {}
  local tokens = vim.split(res.stdout, '\0', { plain = true, trimempty = true })
  local i = 1
  while i <= #tokens do
    local tok = tokens[i]
    local xy, path = tok:sub(1, 2), tok:sub(4)
    if xy:find('R') or xy:find('C') then
      i = i + 1 -- skip original path of a rename/copy
    end
    local group
    if xy == '??' then
      group = 'GitFileUntracked'
    elseif xy:find('A') then
      group = 'Added'
    elseif xy:find('[MRTU]') then
      group = 'Changed'
    end
    if group and path:sub(1, #prefix) == prefix then
      map[path:sub(#prefix + 1)] = group
    end
    i = i + 1
  end
  return map
end

-- file entries colored by git status
local function git_colored_entries(opts)
  local status = git_status_hl()
  local make_file = require('telescope.make_entry').gen_from_file(opts)
  if vim.tbl_isempty(status) then
    return make_file
  end
  return function(line)
    local entry = make_file(line)
    if not entry then
      return entry
    end
    local group = status[vim.fs.normalize(line):gsub('^%./', '')]
    if group then
      local display = entry.display
      entry.display = function(e)
        local text, hls = display
        if type(display) == 'function' then
          text, hls = display(e)
        end
        hls = hls or {}
        table.insert(hls, { { 0, #text }, group })
        return text, hls
      end
    end
    return entry
  end
end

-- search files in cwd
local function search_files()
  local opts = {}
  opts.entry_maker = git_colored_entries(opts)
  require('telescope.builtin').find_files(opts)
end

local function search_files_raw()
  local opts = {
    hidden=true,
    no_ignore=true,
    -- no_ignore_parent=true,
  }
  opts.entry_maker = git_colored_entries(opts)
  require('telescope.builtin').find_files(opts)
end

-- search open buffers
local function search_buffers()
  require('telescope.builtin').buffers()
end

-- picker for lsp references
local function search_references()
  require('telescope.builtin').lsp_references()
end

-- lsp document symbols, in file order when no query is typed
local function search_symbols(kinds)
  return function()
    require('telescope.builtin').lsp_document_symbols({
      symbols = kinds,
      sorting_strategy = 'ascending',
      layout_config = { prompt_position = 'top' },
    })
  end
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
  vim.keymap.set('n', '<leader>/', search_curr_buf, {desc = 'Fuzzy search in current buffer'})
  vim.keymap.set('n', '<leader>b', search_buffers, {desc = 'Search all buffers'})
  vim.keymap.set('n', '<leader>r', search_references, {desc = 'Search all lsp references'})
  vim.keymap.set('n', '<leader>sa', search_symbols(nil), {desc = 'Search all lsp document symbols'})
  vim.keymap.set('n', '<leader>ss', search_symbols({ 'function', 'method', 'class', 'variable' }),
    {desc = 'Search common lsp document symbols'})
  vim.keymap.set('n', '<leader>sf', search_symbols({ 'function' }), {desc = 'Search lsp functions'})
  vim.keymap.set('n', '<leader>sc', search_symbols({ 'class' }), {desc = 'Search lsp classes'})
  vim.keymap.set('n', '<leader>sv', search_symbols({ 'variable' }), {desc = 'Search lsp variables'})
  vim.keymap.set('n', '<leader>sm', search_symbols({ 'method' }), {desc = 'Search lsp methods'})
  vim.keymap.set('n', '<leader><space>', builtin.resume, {desc = 'Resume last search'})

end

------------------------------------------------------

return {
  config = config
}
