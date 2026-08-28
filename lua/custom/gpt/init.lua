local lm_man = require('custom.gpt.lm_man')

local config = {
  default_lm = "qwencode",
  autoload = false,
}

lm_man.setup(config)

vim.api.nvim_create_user_command("LM", function(args)
  -- Split on whitespace (handles multiple spaces)
  local parts = vim.split(args.args, "%s+")
  local subcommand = parts[1]   -- first token is the subcommand

  if subcommand == "test" then
    vim.print(lm_man.request_fitm_completion("the capital of belarus is:", ""))
  elseif subcommand == "stat" then
    lm_man.lm_stat()
  elseif subcommand == "up" then
    lm_man.start_lm()
  elseif subcommand == "kill" then
    lm_man.stop_lm()
  elseif subcommand == "swap" then
    if #parts < 2 then
      vim.notify("Usage: LM swap <lm_name>", vim.log.levels.ERROR)
      return
    end
    local lm_name = parts[2]
    lm_man.swap_lm(lm_name)
  else
    vim.notify("Unknown LM subcommand: " .. subcommand, vim.log.levels.ERROR)
  end
end, {
  nargs = "+",   -- requires at least one argument (the subcommand)
  complete = function(arg_lead, cmd_line, cursor_pos)
    -- Split the command line into tokens (first token is "LM")
    local parts = vim.split(cmd_line, "%s+")
    -- If we are in the swap subcommand, suggest LM names
    if #parts >= 3 and parts[2] == "swap" then
      local lmconfig = require('custom.gpt.lmconfig')
      local lm_names = {}
      for name, _ in pairs(lmconfig) do
        if name:match("^" .. arg_lead) then
          table.insert(lm_names, name)
        end
      end
      return lm_names
    end
    -- Otherwise suggest top‑level subcommands
    return { "test", "stat", "up", "kill", "swap" }
  end,
})

