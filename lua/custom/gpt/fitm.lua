local state = {
  curr_lm_config = {},
  lm_available = false,
  lm_jobid = nil,
}


--------------------------------------------------


local function start_lm_srv()
  if state.curr_lm_config.cmd == nil then
    vim.notify("[fitm.start_lm_srv] no start command", vim.log.levels.ERROR)
    return
  end

  if state.lm_jobid ~= nil then
    vim.notify("[fitm.start_lm_srv] lm already running", vim.log.levels.ERROR)
    return
  end

  local lm_jobid = vim.fn.jobstart(
    vim.list_extend({ state.curr_lm_config.cmd }, state.curr_lm_config.cmd_args),
    {
      on_exit = function(_job_id, exit_code, _event_type)
        state.lm_jobid = nil
        if exit_code ~= 0 then
          vim.notify("[fitm.start_lm_srv] llama-server exited with code " .. exit_code, vim.log.levels.ERROR)
        end
      end,
    }
  )
  state.lm_jobid = lm_jobid
end

local function stop_lm()
  if state.lm_jobid ~= nil then
    vim.fn.jobstop(state.lm_jobid)
    state.lm_jobid = nil
  end

  -- no management for cloud models
  state.lm_available = false
end


local function start_lm()
  if state.curr_lm_config.cmd ~= nil then
    start_lm_srv()
  end

  -- TODO: might want to add conn check
  state.lm_available = true
end

--------------------------------------------------

local function setup(config)
  local lmconfig = require('custom.gpt.lmconfig')
  local sel_lm_config = lmconfig[config.default_lm]

  if sel_lm_config == nil then
    return
  end
  state.curr_lm_config = sel_lm_config

  -- lm startup
  if config.autoload then
    start_lm_srv()
  end

end


local function check_health()
  vim.print(state)
end



--------------------------------------------------

local function request_fitm_completion(pre, suf)

  if not state.lm_available then
    vim.notify("[fitm.request_fitm_completion] lm not available", vim.log.levels.ERROR)
    return
  end

  local lm_impls = require('custom.gpt.glue')
  local lm_kind_impl = lm_impls[state.curr_lm_config.kind]

  if lm_kind_impl == nil then
    vim.notify("[fitm.request_fitm_completion] lm kind not recognized", vim.log.levels.ERROR)
    return
  end

  local lm_kind_fitm_impl = lm_kind_impl.fitm
  if lm_kind_fitm_impl == nil then
    vim.notify("[fitm.request_fitm_completion] fitm not implemented", vim.log.levels.ERROR)
    return
  end

  local res = lm_kind_fitm_impl(pre, suf, state.curr_lm_config)

  return res
end


return {
  setup = setup,
  request_fitm_completion = request_fitm_completion,
  check_health = check_health,
  start_lm = start_lm,
  stop_lm = stop_lm
}

