-- python-syntax: all extra highlighting
vim.g.python_highlight_all = 1

-- rainbow_parentheses
local group = vim.api.nvim_create_augroup("RainbowParentheses", { clear = true })
vim.api.nvim_create_autocmd("VimEnter", { group = group, command = "RainbowParenthesesToggle" })
for _, kind in ipairs({ "Round", "Square", "Braces" }) do
  vim.api.nvim_create_autocmd("Syntax", { group = group, command = "RainbowParenthesesLoad" .. kind })
end
