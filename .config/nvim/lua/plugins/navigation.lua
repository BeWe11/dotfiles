local map = vim.keymap.set

-- EnhancedJumps: jumps that center the cursor, and only switch buffers after
-- notifying first (with a minimal delay)
vim.g.stopFirstAndNotifyTimeoutLen = 1
local jumps = {
  ["<C-O>"] = "Older",
  ["<C-I>"] = "Newer",
  ["g<C-O>"] = "LocalOlder",
  ["g<C-I>"] = "LocalNewer",
  ["<Leader><C-O>"] = "RemoteOlder",
  ["<Leader><C-I>"] = "RemoteNewer",
  ["g;"] = "FarFallbackChangeOlder",
  ["g,"] = "FarFallbackChangeNewer",
}
for lhs, jump in pairs(jumps) do
  map("n", lhs, "<Plug>EnhancedJumps" .. jump .. " zz", { remap = true })
end

-- vim-tmux-navigator: only left and right, C-j / C-k scroll (config/keymaps.lua)
vim.g.tmux_navigator_no_mappings = 1
map("n", "<C-h>", ":TmuxNavigateLeft<CR>", { silent = true })
map("n", "<C-l>", ":TmuxNavigateRight<CR>", { silent = true })
