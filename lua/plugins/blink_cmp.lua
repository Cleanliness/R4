local function config()
  require('blink.cmp').setup(
    {
      keymap = {
        preset = 'super-tab',
        ['<C-y>'] = { 'accept' }
      },
      appearance = {
        use_nvim_cmp_as_default = true,
        nerd_font_variant = 'mono'
      },

      -- Default list of enabled providers defined so that you can extend it
      -- elsewhere in your config, without redefining it, due to `opts_extend`
      sources = {
        default = {
          'lsp',
          'path',
          'snippets',
          'buffer'
        },
      },
      cmdline = {
        enabled = true,
        completion = {
          menu = {auto_show = true}
        }
      },
      completion = {
        menu = {auto_show = true}
      }
    }
  )
end

--------------------------------------------------

return {
  config = config
}

