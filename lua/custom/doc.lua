-- see telescope.nvim/developers.md
local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local previewers = require("telescope.previewers")
local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local utils = require("telescope.utils")


local conf = require("telescope.config").values


local resolve_man_cmd = function()
  return { "apropos", "." }
end

local man_previewdef = function(opts)
  local pager = utils.get_lazy_default(opts.PAGER, function()
    return vim.fn.executable "col" == 1 and { "col", "-bx" } or { "cat" }
  end)
  return previewers.new_buffer_previewer {
    title = "Man Preview",
    get_buffer_by_name = function(_, entry)
      return entry.value .. "/" .. entry.section
    end,

    define_preview = function(self, entry)
      local win_width = vim.api.nvim_win_get_width(self.state.winid)
      putils.job_maker(vim.deepcopy(pager), self.state.bufnr, {
        writer = { "man", entry.section, entry.value },
        env = { ["MANWIDTH"] = win_width, PATH = vim.env.PATH, MANPATH = vim.env.MANPATH },
        value = entry.value .. "/" .. entry.section,
        bufname = self.state.bufname,
      })
      putils.highlighter(self.state.bufnr, "man", opts)
    end,
  }
end

-- adapted from telescope builtin manpage impl
local man_view = function(opts)
  -- manpage sections to list, TODO: allow custom
  opts.sections = { "1" }

  assert(vim.islist(opts.sections), "sections should be a list")
  opts.man_cmd = resolve_man_cmd()
  opts.entry_maker = opts.entry_maker or make_entry.gen_from_apropos(opts)
  opts.env = { PATH = vim.env.PATH, MANPATH = vim.env.MANPATH }

  pickers
    .new(opts, {
      prompt_title = "Man",
      finder = finders.new_oneshot_job(opts.man_cmd, opts),
      previewer = man_previewdef(opts),
      sorter = conf.generic_sorter(opts),
      attach_mappings = function(prompt_bufnr)
        action_set.select:replace(function(_, cmd)
          local selection = action_state.get_selected_entry()
          if selection == nil then
            vim.print("[doc] no selection")
            return
          end

          local args = selection.section .. " " .. selection.value
          actions.close(prompt_bufnr)
          if cmd == "default" or cmd == "horizontal" then
            vim.cmd("Man " .. args)
          elseif cmd == "vertical" then
            vim.cmd("vert Man " .. args)
          elseif cmd == "tab" then
            vim.cmd("tab Man " .. args)
          end
        end)

        return true
      end,
    })
    :find()
end

--------------------------------------------------

local function dispatch_search(prompt)
  if not prompt or prompt == "" then
    return nil
  end

  -- TODO: this is a hack, and slow
  return {"sh", "-c", "echo " .. vim.fn.shellescape(prompt)}
end

--------------------------------------------------

-- define preview window
local function preview_def(self, entry, status)
  if not vim.fn.has("pydoc") then
    print("pydoc not available")
    return
  end
  local cmd = {"pydoc", entry.value}
  vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, {"Loading..."})
  vim.api.nvim_buf_set_option(self.state.bufnr, "filetype", "man")
  vim.api.nvim_buf_set_option(self.state.bufnr, "wrap", true)        -- Enable text wrapping
  vim.api.nvim_buf_set_option(self.state.bufnr, "linebreak", true)   -- Break at word boundaries

  vim.fn.jobstart(cmd, {
    stdout_buffered = true,
    on_stdout = function(_, data)
      if data then
        vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, data)
      else
        vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, {"No documentation found."})
      end
    end,
    })
end

--------------------------------------------------

-- TODO: custom prefixes
-- e.g. man pages, etc.
local function doc_search()
  pickers.new({}, {
    prompt_title = "Doc Search",
    finder = finders.new_async_job({command_generator = dispatch_search}),
    sorter = conf.generic_sorter({}),
    previewer = previewers.new_buffer_previewer({
      define_preview = preview_def,
    }),
  }):find()
end



vim.keymap.set("n", "<leader>d", function()
  doc_search()
end, { noremap = true, silent = true })

