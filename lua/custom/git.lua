-- thin wrapper around git that swaps in Telescope pickers where a
-- git command is a read-only listing, and otherwise passes straight to git.
--
--   :Git                    -> status picker
--   :Git status             -> status picker        (with args: raw git)
--   :Git log                -> commits picker       (with args: raw git)
--   :Git log [--] %         -> buffer commits picker
--   :Git branch             -> branches picker      (with args: raw git, e.g. -d foo)
--   :Git switch / checkout  -> branches picker      (with args: raw git)
--   :Git stash list         -> stash picker         (bare `stash` pushes, like git)
--   :Git ls-files           -> files picker         (with args: raw git)
--   :Git commit [flags]     -> message buffer; commits when the buffer is closed
--   :Git commit -m/-F/-C/--no-edit ... -> raw git
--   anything else           -> raw git

local function notify(msg, ok)
  vim.notify(vim.trim(msg), ok and vim.log.levels.INFO or vim.log.levels.ERROR)
end

-- Raw passthrough. `!` and `#` are escaped so they reach the shell literally
-- (e.g. "fix #123"); `%` is left alone so `:Git add %` still means this file.
local function git_raw(cmdline)
  vim.cmd('!git ' .. vim.fn.escape(cmdline, '!#'))
end

-- True if the commit flags already supply a message, i.e. git wouldn't open an editor.
local function has_message(fargs)
  for _, a in ipairs(fargs) do
    if a == '--no-edit'
      or a:match('^%-%-message') or a:match('^%-%-file')
      or a:match('^%-%-reuse%-message') or a:match('^%-%-fixup')
      or a:match('^%-[^-]*[mFC]') -- -m, -F, -C, and clusters like -am
    then
      return true
    end
  end
  return false
end

-- Bare `git commit` (optionally with --amend, -a, etc.): edit the message in a
-- buffer, then run the commit when that buffer is closed. Like git, an empty
-- message (after stripping # comments) aborts the commit.
local function commit_in_buffer(fargs)
  local amend = vim.tbl_contains(fargs, '--amend')

  local lines = { '' }
  if amend then
    lines = vim.fn.systemlist({ 'git', 'log', '-1', '--format=%B' })
    if vim.v.shell_error ~= 0 then
      return notify(table.concat(lines, '\n'), false)
    end
  end

  vim.list_extend(lines, {
    '# Please enter the commit message for your changes. Lines starting',
    "# with '#' will be ignored, and an empty message aborts the commit.",
    '#',
  })
  for _, l in ipairs(vim.fn.systemlist({ 'git', 'status' })) do
    table.insert(lines, (('# ' .. l):gsub('%s+$', '')))
  end
  if vim.v.shell_error ~= 0 then
    return notify('Not a git repository', false)
  end

  -- Keep the message file inside the repo's git dir (works for worktrees too)
  -- rather than $TMPDIR, which may not be writable. A separate name from
  -- COMMIT_EDITMSG avoids racing git, which rewrites that file during commit.
  local path = vim.fn.systemlist({ 'git', 'rev-parse', '--git-path', 'NVIM_COMMIT_EDITMSG' })[1]
  path = vim.fn.fnamemodify(path, ':p')
  vim.fn.writefile(lines, path)
  vim.cmd('split ' .. vim.fn.fnameescape(path))

  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].filetype = 'gitcommit'
  vim.bo[buf].bufhidden = 'wipe'
  vim.api.nvim_win_set_cursor(0, { 1, 0 })

  vim.api.nvim_create_autocmd('BufWipeout', {
    buffer = buf,
    once = true,
    callback = vim.schedule_wrap(function()
      -- user flags come after --cleanup so an explicit --cleanup=... wins
      local cmd = vim.list_extend({ 'git', 'commit', '--cleanup=strip', '-F', path }, fargs)
      local out = vim.fn.system(cmd)
      notify(out, vim.v.shell_error == 0)
      vim.fn.delete(path)
    end),
  })
end

local create_git_usr_cmd = function(builtin)
  -- Each handler gets the args after the subcommand. Return true if handled;
  -- returning false/nil falls through to raw git.
  local handlers = {
    status = function(rest)
      if #rest == 0 then builtin.git_status(); return true end
    end,

    log = function(rest)
      if #rest == 0 then builtin.git_commits(); return true end
      local only_this_file = (#rest == 1 and rest[1] == '%')
        or (#rest == 2 and rest[1] == '--' and rest[2] == '%')
      if only_this_file then builtin.git_bcommits(); return true end
    end,

    branch = function(rest)
      if #rest == 0 then builtin.git_branches(); return true end
    end,

    stash = function(rest)
      if #rest == 1 and rest[1] == 'list' then builtin.git_stash(); return true end
    end,

    ['ls-files'] = function(rest)
      if #rest == 0 then builtin.git_files(); return true end
    end,

    commit = function(rest)
      if not has_message(rest) then commit_in_buffer(rest); return true end
    end,
  }
  -- bare switch/checkout do nothing useful in git; pick a branch instead
  handlers.switch = handlers.branch
  handlers.checkout = handlers.branch

  vim.api.nvim_create_user_command('Git', function(args)
    local sub = args.fargs[1]
    if not sub then
      builtin.git_status()
      return
    end

    local handler = handlers[sub]
    if handler and handler(vim.list_slice(args.fargs, 2)) then
      return
    end
    git_raw(args.args)
  end, {
    nargs = '*',
    complete = function(arglead, cmdline)
      -- first arg: real git subcommands (incl. aliases); after that: files
      local nwords = #vim.split(cmdline, '%s+', { trimempty = true })
      if nwords == 1 or (nwords == 2 and arglead ~= '') then
        local cmds = vim.fn.systemlist({ 'git', '--list-cmds=main,others,alias,nohelpers' })
        return vim.tbl_filter(function(c) return vim.startswith(c, arglead) end, cmds)
      end
      return vim.fn.getcompletion(arglead, 'file')
    end,
  })
end

-------------------------------------------------------

local init = function()
  -- dep guard
  local ok, builtin = pcall(require, 'telescope.builtin')
  ok = ok and vim.fn.executable('git')

  if not ok then
    return
  end

  create_git_usr_cmd(builtin)
end

init()

