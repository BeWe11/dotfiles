-- python-syntax: all extra highlighting
vim.g.python_highlight_all = 1

-- rainbow_parentheses
local group = vim.api.nvim_create_augroup("RainbowParentheses", { clear = true })
vim.api.nvim_create_autocmd("VimEnter", { group = group, command = "RainbowParenthesesToggle" })
vim.api.nvim_create_autocmd("Syntax", {
  group = group,
  callback = function()
    -- Neovim enables syntax before the plugin is loaded
    if vim.fn.exists(":RainbowParenthesesLoadRound") == 0 then return end
    for _, kind in ipairs({ "Round", "Square", "Braces" }) do
      vim.cmd("RainbowParenthesesLoad" .. kind)
    end
  end,
})
