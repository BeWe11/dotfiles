-- fugitive
local map = vim.keymap.set
map("n", "<leader>ge", ":Gedit<CR>", { desc = "Git: index version of the file" })
map("n", "<leader>gE", ":Gvsplit<CR>", { desc = "Git: index version in a split" })
map("n", "<leader>gd", ":Gvdiffsplit<CR>", { desc = "Git: diff against the index" })
map("n", "<leader>gD", ":Gvdiffsplit HEAD^<CR>", { desc = "Git: diff against the previous commit" })
map("n", "<leader>gs", ":Git<CR>", { desc = "Git status" })
map("n", "<leader>gS", ":Git<CR><C-w>T", { desc = "Git status in a new tab" })
map("n", "<leader>gl", ":silent! 0Gclog<CR>", { desc = "History of the current file" })
map("v", "<leader>gb", ":Git blame<CR>", { desc = "Git blame" })
map("n", "<leader>gp", ":Git push<CR>", { desc = "Git push" })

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
  -- Changed lines in the sign column blue like VS Code. base16 colors them
  -- with the grey of the line numbers, which is hard to tell apart.
  local blue = vim.api.nvim_get_hl(0, { name = "Function", link = false }).fg
  vim.api.nvim_set_hl(0, "GitSignsChange", { fg = blue })
  -- Staged changes in the same colors (gitsigns darkens them until they are
  -- barely visible), they are told apart by their dashed bar
  for _, kind in ipairs({ "Add", "Change", "Delete", "Changedelete", "Topdelete" }) do
    vim.api.nvim_set_hl(0, "GitSignsStaged" .. kind, { link = "GitSigns" .. kind })
  end
end
set_git_colors()
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("FugitiveColors", { clear = true }),
  callback = set_git_colors,
})

-- gitsigns: changed lines in the sign column, staging and resetting hunks
local gitsigns = require("gitsigns")
gitsigns.setup({
  signs_staged = { add = { text = "╏" }, change = { text = "╏" } },
})

-- ]c / [c: next/previous hunk, centered. In diff mode Neovim's own ]c / [c.
local function hunk(key, direction)
  return function()
    if vim.wo.diff then
      vim.cmd.normal({ vim.v.count1 .. key .. "zz", bang = true })
    else
      gitsigns.nav_hunk(direction, nil, function() vim.cmd("normal! zz") end)
    end
  end
end
map("n", "]c", hunk("]c", "next"), { desc = "Next hunk" })
map("n", "[c", hunk("[c", "prev"), { desc = "Previous hunk" })

-- Run a hunk action on the selected lines, then leave Visual mode
local function on_selection(action)
  return function()
    action({ vim.fn.line("."), vim.fn.line("v") })
    vim.cmd("normal! \27")
  end
end
map("n", "<leader>hs", gitsigns.stage_hunk, { desc = "Stage/unstage hunk" })
map("x", "<leader>hs", on_selection(gitsigns.stage_hunk), { desc = "Stage/unstage selected lines" })
map("n", "<leader>hr", gitsigns.reset_hunk, { desc = "Reset hunk" })
map("x", "<leader>hr", on_selection(gitsigns.reset_hunk), { desc = "Reset selected lines" })
map("n", "<leader>hS", gitsigns.stage_buffer, { desc = "Stage file" })
map("n", "<leader>hR", gitsigns.reset_buffer, { desc = "Reset file" })
map("n", "<leader>hp", gitsigns.preview_hunk_inline, { desc = "Preview hunk inline" })
map("n", "<leader>hb", function() gitsigns.blame_line({ full = true }) end, { desc = "Blame line" })
map("n", "<leader>hB", gitsigns.toggle_current_line_blame, { desc = "Toggle blame at end of line" })
map("n", "<leader>hq", function() gitsigns.setqflist("all") end, { desc = "Hunks of all files in quickfix" })
map({ "o", "x" }, "ih", gitsigns.select_hunk, { desc = "Hunk" })
