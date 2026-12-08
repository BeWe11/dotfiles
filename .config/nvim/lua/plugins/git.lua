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
