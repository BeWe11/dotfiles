local map = vim.keymap.set

-- Jump list and change list, centering the cursor
for _, key in ipairs({ "<C-o>", "<C-i>", "g;", "g," }) do
  map("n", key, key .. "zz", { desc = "Like " .. key .. ", centered" })
end

-- vim-tmux-navigator: only left and right, C-j / C-k scroll (config/keymaps.lua)
vim.g.tmux_navigator_no_mappings = 1
map("n", "<C-h>", ":TmuxNavigateLeft<CR>", { silent = true, desc = "Window or tmux pane to the left" })
map("n", "<C-l>", ":TmuxNavigateRight<CR>", { silent = true, desc = "Window or tmux pane to the right" })
