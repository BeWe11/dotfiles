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

-- gitsigns: changed lines in the sign column, staging and resetting hunks
local gitsigns = require("gitsigns")
gitsigns.setup()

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
