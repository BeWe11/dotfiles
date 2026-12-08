-- fugitive
local map = vim.keymap.set
map("n", "<leader>ge", ":Gedit<CR>")
map("n", "<leader>gE", ":Gvsplit<CR>")
map("n", "<leader>gd", ":Gvdiffsplit<CR>")
map("n", "<leader>gD", ":Gvdiffsplit HEAD^<CR>")
map("n", "<leader>gs", ":Git<CR>")
map("n", "<leader>gS", ":Git<CR><C-w>T", { desc = "Git status in a new tab" })
map("n", "<leader>gl", ":silent! 0Gclog<CR>", { desc = "History of the current file" })
map("v", "<leader>gb", ":Git blame<CR>")
map("n", "<leader>gp", ":Git push<CR>")

-- Git's colors: status headings like `git status` and the commit message
-- (unstaged red, staged green, untracked yellow), commit hashes yellow like
-- `git log`. fugitive and Neovim's git syntax link them to code groups
-- (Macro, Include, PreCondit, Identifier), which colorschemes color for code.
-- Applied on every colorscheme change, which clears them.
local function set_git_colors()
  vim.api.nvim_set_hl(0, "fugitiveUnstagedHeading", { link = "gitcommitDiscardedFile" })
  vim.api.nvim_set_hl(0, "fugitiveStagedHeading", { link = "gitcommitSelectedFile" })
  vim.api.nvim_set_hl(0, "fugitiveUntrackedHeading", { link = "gitcommitUntrackedFile" })
  local yellow = vim.api.nvim_get_hl(0, { name = "Type", link = false }).fg
  vim.api.nvim_set_hl(0, "fugitiveHash", { fg = yellow })
  vim.api.nvim_set_hl(0, "gitHash", { fg = yellow })
end
set_git_colors()
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("FugitiveColors", { clear = true }),
  callback = set_git_colors,
})
