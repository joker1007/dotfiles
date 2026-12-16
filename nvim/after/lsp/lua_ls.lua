local lsp_common = require "lsp_common"
local on_attach = lsp_common.on_attach
local capabilities = lsp_common.make_lsp_capabilities()

return {
  capabilities = capabilities,
  on_attach = on_attach,
  settings = {
    Lua = {
      runtime = {
        version = "LuaJIT",
      },
      diagnostics = {
        globals = { "vim", "hl" },
      },
      workspace = {
        -- Neovim runtime and plugins are added on demand by lazydev.nvim
        library = { "/usr/share/hypr/stubs" },
        checkThirdParty = false,
      },
      telemetry = {
        enable = false,
      },
    },
  },
}
