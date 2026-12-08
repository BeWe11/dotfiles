-- Language servers. Their definitions (cmd, filetypes, root markers) come from
-- nvim-lspconfig's lsp/ folder, after/lsp/<name>.lua adds settings on top.
-- The dbt language server is started in lua/dbt/.
local M = {}

-- blink.cmp adds its completion capabilities to all vim.lsp.config servers
-- itself, this is for servers started with vim.lsp.start (dbt)
M.capabilities = require("blink.cmp").get_lsp_capabilities(nil, true)

vim.lsp.enable({ "basedpyright", "ruff", "tsc", "html", "jsonls", "yamlls", "lua_ls" })

-- Inlay hints: types and parameter names the server infers, shown as grey
-- text in the code (not part of the file)
vim.lsp.inlay_hint.enable(true)
vim.keymap.set("n", "<leader>ih", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "lsp: toggle inlay hints" })

-- Keep gq wrapping text (comments, docstrings), formatting lives on
-- <leader>F (conform). Neovim hands gq to a language server that can format
-- while 'formatexpr' is empty, an expression that returns 1 means Vim's own
-- formatting.
vim.opt.formatexpr = "1"

-- Open locations (definition, declaration, ...) in a new tab. If there are
-- several, jump to the first one and list all of them in the quickfix window.
local function in_tab(opts)
  local items = opts.items
  local first = items[1]
  vim.cmd.tabedit(vim.fn.fnameescape(first.filename))
  vim.api.nvim_win_set_cursor(0, { first.lnum, first.col - 1 })
  vim.cmd("normal! zz")

  if #items > 1 then
    vim.fn.setqflist({}, " ", { title = opts.title, items = items })
    vim.cmd("copen")
    vim.cmd("wincmd p")
  end
end

local map = vim.keymap.set
map("n", "gd", function() vim.lsp.buf.definition({ on_list = in_tab }) end, { desc = "lsp: definition in new tab" })
map("n", "gD", function() vim.lsp.buf.declaration({ on_list = in_tab }) end, { desc = "lsp: declaration in new tab" })
map("n", "1gD", function() vim.lsp.buf.type_definition({ on_list = in_tab }) end, { desc = "lsp: type definition in new tab" })
map("n", "<c-]>", function() vim.lsp.buf.implementation({ on_list = in_tab }) end, { desc = "lsp: implementation in new tab" })
map("n", "K", vim.lsp.buf.hover, { desc = "lsp: hover" })
-- Neovim's grn (rename), gra (code action), grr (references), gri
-- (implementation), grt (type definition) and gO (symbols) work as they are,
-- fzf-lua shows the lists (lua/plugins/fzf.lua)

return M
