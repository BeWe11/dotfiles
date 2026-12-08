-- Mappings without plugins. Plugin mappings live next to the plugin's config.
local map = vim.keymap.set

-- Buffers
map("n", "<leader>bj", ":bnext<CR>")
map("n", "<leader>bk", ":bprevious<CR>")
map("n", "<leader>bw", ":bp|bd #<CR>", { desc = "Close buffer, keep window" })

-- Windows
map("n", "<leader>s", ":wincmd r<CR>", { desc = "Rotate windows" })
map("n", "<leader>sv", ":vsplit<CR>")
map("n", "<leader>sh", ":split<CR>")

-- Scrolling and movement
map("n", "<C-j>", "<C-d>zz")
map("n", "<C-k>", "<C-u>zz")
map("n", "[c", "[czz")
map("n", "]c", "]czz")
-- Quickfix entries, like Neovim's [q / ]q (with a count), centered
map("n", "[q", "<Cmd>exe v:count1 'cprevious'<CR>zz", { desc = "Previous quickfix entry" })
map("n", "]q", "<Cmd>exe v:count1 'cnext'<CR>zz", { desc = "Next quickfix entry" })
-- Move by screen line in wrapped text
for _, key in ipairs({ "k", "j", "0", "$" }) do
  map("", key, "g" .. key, { silent = true })
end
-- Disable arrow keys
for _, key in ipairs({ "<Left>", "<Right>", "<Up>", "<Down>" }) do
  map("", key, "<Nop>")
end

-- Toggle comments with Neovim's built-in gc (count and selection work too)
map("n", "<leader>c<space>", "gcc", { remap = true, desc = "Toggle comment" })
map("x", "<leader>c<space>", "gc", { remap = true, desc = "Toggle comment" })

-- Misc
map("n", "<S-l>", ":nohl<CR><C-l>", { silent = true, desc = "Clear search highlight" })
map("n", "cp", ':let @+ = expand("%:p")<CR>', { desc = "Copy file path" })
map("n", "<leader>ev", ":vsplit $MYVIMRC<CR>", { desc = "Edit init.lua" })
map("n", "<leader>lv", ":source $MYVIMRC<CR>", { desc = "Reload init.lua" })
