-- ruff's language server lints with the project's ruff settings and offers
-- fixes as code actions. Hover is left to basedpyright.
return {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
}
