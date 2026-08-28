local llamacpp_server_bin = vim.fn.expand("~/m/phat/programs/llama.cpp/build/bin/llama-server")

return {

granite = {
  cmd = llamacpp_server_bin,
  kind = "llamacpp_server",
  endpoint = "http://localhost:19844",
  cmd_args = {
    "--port", "19844",
    "--ctx-size", "8192",
    "-m", vim.fn.expand("~/m/phat/models/granite-4.1-3b-q4_k_m.gguf")
  },
  model_args = {
    max_tokens = 128,
    temperature = 0.2,
  }
},

granite2 = {
  cmd = llamacpp_server_bin,
  kind = "llamacpp_server",
  endpoint = "http://localhost:19844",
  cmd_args = {
    "--port", "19844",
    "--ctx-size", "8192",
    "-m", vim.fn.expand("~/m/phat/models/granite4.2-3b-q6_k.gguf")
  },
  model_args = {
    max_tokens = 128,
    temperature = 0.2,
  }
},

qwencode = {
  cmd = llamacpp_server_bin,
  kind = "llamacpp_server",
  endpoint = "http://localhost:19844",
  cmd_args = {
    "--port", "19844",
    "--ctx-size", "8192",
    "-m", vim.fn.expand("~/m/phat/models/qwen2.5-coder-1.5b-q8_0.gguf")
  },
  model_args = {
    max_tokens = 128,
    temperature = 0.2,
  }
}

}
