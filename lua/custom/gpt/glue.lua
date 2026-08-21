local curl = require("plenary.curl")


-- TODO: pass config in?
--------------------------------------------------
-- codestral api capabilities

-- mistral fitm api boilerplate
local function codestral_call(pre, suf, lm_conf)

  local endpoint = "https://codestral.mistral.ai/v1/fim/completions"

  if pre == nil and suf == nil then
    return
  end

  API_KEY = os.getenv("MISTRAL_API_KEY")

  if not API_KEY then
    return
  end

  local headers = {
    ['Content-Type'] = 'application/json',
    ['Authorization'] = 'Bearer ' .. API_KEY,
  }

  local body = vim.fn.json_encode({
    model = "codestral-latest",
    prompt = pre,
    suffix = suf,
    max_tokens = 128,
    temperature = 0
  })

  local resp = curl.post({
    url = state.curr_endpoint,
    headers = headers,
    body = body,
    accept = "application/json"
  })


  if resp.status and resp.status == 200 then
    local res = vim.fn.json_decode(resp.body)
    return res.choices[1].message.content
  end

end

--------------------------------------------------
-- llama.cpp server capabilities

-- llama.cpp llama-server fill in the middle
local function llamacpp_fitm_call(pre, suf, lm_conf)


  if pre == nil and suf == nil then
    return
  end

  local headers = {
    ['Content-Type'] = 'application/json',
  }

  local body = vim.fn.json_encode(vim.list_extend({
    input_prefix = pre,
    input_suffix = suf,
  }, lm_conf.model_args))


  local resp = curl.post({
    url = lm_conf.endpoint .. "/infill",
    headers = headers,
    body = body,
    accept = "application/json",
    timeout = 5000, -- Timeout after 5 seconds
  })

  if resp.status and resp.status == 200 then
    local res = vim.fn.json_decode(resp.body)
    return res.content
  end

end

--------------------------------------------------

return {
  llamacpp_server = {
    fitm = llamacpp_fitm_call
  },

  codestral = {
    fitm = codestral_call
  }
}
