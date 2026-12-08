-- Lua is only written for Neovim here: Neovim's LuaJIT, its API (vim.*) and
-- the installed plugins (their setup options), unless a project configures
-- lua_ls itself with a .luarc.json
return {
  on_init = function(client)
    local folder = client.workspace_folders and client.workspace_folders[1].name
    if folder and (vim.uv.fs_stat(folder .. "/.luarc.json") or vim.uv.fs_stat(folder .. "/.luarc.jsonc")) then
      return
    end
    client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua or {}, {
      runtime = { version = "LuaJIT", path = { "lua/?.lua", "lua/?/init.lua" } },
      workspace = {
        checkThirdParty = false,
        library = { vim.env.VIMRUNTIME, vim.fn.stdpath("data") .. "/site/pack/core/opt" },
      },
    })
  end,
  settings = { Lua = { hint = { enable = true } } },
}
