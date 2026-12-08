local map = vim.keymap.set

-- auto-pairs
vim.g.AutoPairsMultilineClose = 0

-- vim-closetag
vim.g.closetag_filenames = "*.html,*.xhtml,*.phtml"

-- vim-unimpaired: center the quickfix entry. Mapped on VimEnter to replace
-- the [q / ]q mappings of unimpaired and Neovim's defaults.
vim.api.nvim_create_autocmd("VimEnter", {
  group = vim.api.nvim_create_augroup("UnimpairedQuickfix", { clear = true }),
  callback = function()
    map("n", "[q", "<Plug>unimpairedQPreviouszz", { remap = true })
    map("n", "]q", "<Plug>unimpairedQNextzz", { remap = true })
  end,
})

-- tabular: align on "=", or on the text under the cursor / the selection
map("n", "<leader>ae", ":Tab /=<CR>")
map("x", "<leader>ae", ":Tab /=<CR>")
map("n", "<leader>ac", 'y :Tab /<C-R>"<CR>')
map("x", "<leader>ac", 'y :Tab /<C-R>"<CR>')
