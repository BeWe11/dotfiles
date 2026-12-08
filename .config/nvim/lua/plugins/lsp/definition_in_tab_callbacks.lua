-- Open LSP locations (definition, declaration, ...) in a new tab. If there are
-- several, jump to the first one and list all of them in the quickfix window.
--
-- Since Neovim 0.11 vim.lsp.buf.definition() & co. no longer go through
-- vim.lsp.handlers, so this is passed to them as the on_list option instead.
local M = {}

function M.on_list(opts)
  local items = opts.items
  local first = items[1]
  vim.cmd.tabedit(vim.fn.fnameescape(first.filename))
  vim.api.nvim_win_set_cursor(0, { first.lnum, first.col - 1 })
  vim.cmd('normal! zz')

  if #items > 1 then
    vim.fn.setqflist({}, ' ', { title = opts.title, items = items })
    vim.cmd('copen')
    vim.cmd('wincmd p')
  end
end

return M
