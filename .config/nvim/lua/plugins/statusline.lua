-- Replacement for lsp-status.nvim's status(), which calls the deprecated
-- vim.lsp.buf_get_clients(). Same symbols as lsp-status' defaults.
local diagnostic_indicators = {
  { vim.diagnostic.severity.ERROR, '\239\129\158' }, -- nf-fa-ban
  { vim.diagnostic.severity.WARN, '\239\129\177' },  -- nf-fa-warning
  { vim.diagnostic.severity.INFO, '🛈' },
  { vim.diagnostic.severity.HINT, '❗' },
}
local indicator_ok = '\239\128\140' -- nf-fa-check

function LspStatusline()
  if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then
    return ''
  end
  local counts = vim.diagnostic.count(0)
  local parts = {}
  for _, indicator in ipairs(diagnostic_indicators) do
    local count = counts[indicator[1]]
    if count and count > 0 then
      table.insert(parts, indicator[2] .. ' ' .. count)
    end
  end
  if #parts == 0 then
    table.insert(parts, indicator_ok)
  end
  return ' 🇻 ' .. table.concat(parts, ' ') .. ' '
end

vim.g.airline_theme = "base16"
vim.g.airline_powerline_fonts = 1
vim.fn["airline#parts#define_function"]("lsp", "v:lua.LspStatusline")
vim.g.airline_section_y = vim.fn["airline#section#create_right"]({ "ffenc", "lsp" })
