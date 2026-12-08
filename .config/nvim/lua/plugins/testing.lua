-- vim-test: the nearest test runs in a terminal split, file and suite with :!
vim.g["test#strategy"] = { nearest = "neovim", file = "basic", suite = "basic" }
vim.g["test#neovim#start_normal"] = 1
vim.g["test#basic#start_normal"] = 1
vim.g["test#neovim#term_position"] = "bel"
vim.g["test#python#pytest#options"] = "-v"

local map = vim.keymap.set
map("n", "<leader>tt", ":TestNearest<CR>", { silent = true })
map("n", "<leader>tT", ":TestFile<CR>", { silent = true })
map("n", "<leader>ta", ":TestSuite<CR>", { silent = true })
map("n", "<leader>tl", ":TestLast<CR>", { silent = true })
map("n", "<leader>tg", ":TestVisit<CR>", { silent = true })
