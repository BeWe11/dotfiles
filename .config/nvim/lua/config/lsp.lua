-- Language servers. Their definitions (cmd, filetypes, root markers) come from
-- nvim-lspconfig's lsp/ folder, after/lsp/<name>.lua adds settings on top.
-- The dbt language server is started in lua/dbt/.
local M = {}

-- blink.cmp adds its completion capabilities to all vim.lsp.config servers
-- itself, this is for servers started with vim.lsp.start (dbt)
M.capabilities = require("blink.cmp").get_lsp_capabilities(nil, true)

vim.lsp.enable({ "basedpyright", "ruff", "tsc" })

-- Keep gq wrapping text (comments, docstrings). Neovim lets a language server
-- that can format take it over, formatting lives on <leader>F (conform).
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("LspKeepFormatexpr", { clear = true }),
  callback = function(args)
    vim.bo[args.buf].formatexpr = ""
  end,
})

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
map("n", "gr", vim.lsp.buf.references, { desc = "lsp: references" })
map("n", "g0", vim.lsp.buf.document_symbol, { desc = "lsp: document symbols" })
map("n", "gW", vim.lsp.buf.workspace_symbol, { desc = "lsp: workspace symbols" })

return M
