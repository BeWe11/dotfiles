-- fugitive
local map = vim.keymap.set
map("n", "<leader>ge", ":Gedit<CR>", { desc = "Git: index version of the file" })
map("n", "<leader>gE", ":Gvsplit<CR>", { desc = "Git: index version in a split" })
map("n", "<leader>gd", ":Gvdiffsplit<CR>", { desc = "Git: diff against the index" })
map("n", "<leader>gD", ":leftabove Gvdiffsplit HEAD^<CR>", { desc = "Git: diff against the previous commit" })
map("n", "<leader>gs", ":Git<CR>", { desc = "Git status" })
map("n", "<leader>gS", ":Git<CR><C-w>T", { desc = "Git status in a new tab" })
map("n", "<leader>gl", ":silent! 0Gclog<CR>", { desc = "History of the current file" })
map("v", "<leader>gb", ":Git blame<CR>", { desc = "Git blame" })
map("n", "<leader>gp", ":Git push<CR>", { desc = "Git push" })

-- Side-by-side diffs (<leader>gd) like GitHub: the old version in red, the new
-- one in green, the gaps opposite lines only the other side has hatched in
-- gray. Vim colors lines one side has as added on both sides. The new side is
-- the file on disk, else the right (or lower) window. Colors from
-- lua/plugins/colorscheme.lua.
local diff_sides = {
  old = "DiffAdd:DiffLineDelete,DiffChange:DiffLineDelete,DiffText:DiffWordDelete,"
    .. "DiffTextAdd:DiffWordDelete,DiffDelete:DiffFiller",
  new = "DiffAdd:DiffLineAdd,DiffChange:DiffLineAdd,DiffText:DiffWordAdd,"
    .. "DiffTextAdd:DiffWordAdd,DiffDelete:DiffFiller",
}

local function color_diff_sides()
  local wins = vim.api.nvim_tabpage_list_wins(0)
  local diffs = vim.tbl_filter(function(win) return vim.wo[win].diff end, wins)
  local side = {}
  if #diffs == 2 then
    local function on_disk(win) return not vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win)):find("://") end
    local a, b = vim.api.nvim_win_get_position(diffs[1]), vim.api.nvim_win_get_position(diffs[2])
    local old, new = diffs[1], diffs[2]
    if on_disk(old) ~= on_disk(new) then
      if on_disk(old) then old, new = new, old end
    elseif a[2] > b[2] or (a[2] == b[2] and a[1] > b[1]) then
      old, new = new, old
    end
    side = { [old] = diff_sides.old, [new] = diff_sides.new }
  end
  -- 3-way merges keep the plain colors; windows that leave a diff (or were
  -- split off one) lose theirs
  for _, win in ipairs(wins) do
    local current = vim.wo[win].winhighlight
    if side[win] then
      vim.wo[win].winhighlight = side[win]
    elseif current == diff_sides.old or current == diff_sides.new then
      vim.wo[win].winhighlight = ""
    end
  end
end

-- Scheduled: runs after the command that opened the diff has finished, and so
-- after diffs.nvim, which gives every diff window its own colors on :set diff
vim.api.nvim_create_autocmd({ "DiffUpdated", "WinEnter", "OptionSet" }, {
  group = vim.api.nvim_create_augroup("DiffSides", { clear = true }),
  callback = function(args)
    if args.event ~= "OptionSet" or args.match == "diff" then
      vim.schedule(color_diff_sides)
    end
  end,
})

-- diffs.nvim: the diffs in fugitive's status (=) and commit buffers keep the
-- code's syntax colors (Tree-sitter) on the same green and red as above. In
-- :Git status, du / dU open a file's unified diff. Read when its plugin/ file
-- is sourced, after init.lua.
vim.g.diffs = {
  integrations = { fugitive = true },
  highlights = {
    -- Each hunk is parsed with this many lines of the file around it, so a
    -- hunk inside a long comment or string is still read as one
    context = { lines = 200 },
    -- No marks on single changed characters: they speckle lines that were
    -- rewritten wherever the two share letters
    intra = { enabled = false },
    overrides = {
      DiffsAdd = { link = "DiffLineAdd" },
      DiffsAddText = { link = "DiffWordAdd" },
      DiffsDelete = { link = "DiffLineDelete" },
      DiffsDeleteText = { link = "DiffWordDelete" },
    },
  },
}

-- diffs.nvim finds the files for that context in the folder above the git
-- directory, which in a worktree is .git/worktrees/<name>: tell it the work
-- tree. Runs before diffs.nvim attaches, its autocmd comes from plugin/.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("DiffsWorkTree", { clear = true }),
  pattern = { "fugitive", "git", "gitcommit" },
  callback = function(args)
    local ok, root = pcall(vim.fn.FugitiveWorkTree)
    if ok and root ~= "" then
      vim.b[args.buf].diffs_repo_root = root
    end
  end,
})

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
