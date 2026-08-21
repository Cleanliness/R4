local fitm = require('custom.gpt.fitm')

local config = {
  default_lm = "qwencode",
  autoload = false,
}

fitm.setup(config)

-- all commands
vim.api.nvim_create_user_command("LMFitmTest", function()
  vim.print(fitm.request_fitm_completion("the capital of belarus is:", ""))
end, {})
vim.api.nvim_create_user_command("LMstat", fitm.check_health, {})
vim.api.nvim_create_user_command("LMup", fitm.start_lm, {})
vim.api.nvim_create_user_command("LMkill", fitm.stop_lm, {})

