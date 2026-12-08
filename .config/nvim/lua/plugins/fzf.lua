-- fzf-lua: fuzzy finding in a floating window. Previews start hidden (toggle
-- with ?), the capitalised mappings open fullscreen with the preview shown.
-- Every picker is also available as :FzfLua <picker>.
local fzf = require("fzf-lua")

fzf.setup({
  fzf_colors = true, -- take the colors from the colorscheme
  -- fzf's own layout: prompt at the bottom, best match right above it
  fzf_opts = { ["--layout"] = "default" },
  winopts = {
    width = 0.9,
    height = 0.6,
    preview = { layout = "horizontal", horizontal = "right:50%", hidden = true },
  },
  keymap = {
    -- [1] = true keeps the default bindings
    builtin = { true, ["?"] = "toggle-preview" }, -- Neovim previewer (files)
    fzf = { true, ["?"] = "toggle-preview" }, -- fzf previewer (git)
  },
  files = {
    -- Like $FZF_DEFAULT_COMMAND: also hidden files (the default) and symlinks
    rg_opts = [[--color=never --files --follow -g "!.git"]],
  },
  -- Match the line text only, not the file name
  grep = { fzf_opts = { ["--exact"] = true } },
  git = {
    commits = {
      winopts = { preview = { horizontal = "right:70%", hidden = false } },
      -- Open the commit with fugitive instead of checking it out
      actions = {
        ["enter"] = function(selected)
          vim.cmd("Gedit " .. selected[1]:match("^%S+"))
        end,
      },
    },
    bcommits = {
      winopts = { preview = { horizontal = "right:70%", hidden = false } },
    },
  },
})

local fullscreen = { winopts = { fullscreen = true, preview = { hidden = false } } }
-- fzf-lua writes into the options it gets (grep_visual stores the selection
-- as the search), so every call gets its own copy
local function picker(name, opts)
  return function() fzf[name](vim.deepcopy(opts)) end
end

local map = vim.keymap.set
map("n", "<leader>ff", picker("files"), { desc = "Files" })
map("n", "<leader>fF", picker("files", fullscreen), { desc = "Files (fullscreen)" })
map("n", "<leader>fgf", picker("git_files"), { desc = "Git files" })
map("n", "<leader>fgF", picker("git_files", fullscreen), { desc = "Git files (fullscreen)" })
map("n", "<leader>fbb", picker("buffers"), { desc = "Buffers" })
map("n", "<leader>fbB", picker("buffers", fullscreen), { desc = "Buffers (fullscreen)" })
-- Search all lines in the project, or the lines containing the selection
map("n", "<leader>fi", picker("grep_project"), { desc = "Grep project" })
map("n", "<leader>fI", picker("grep_project", fullscreen), { desc = "Grep project (fullscreen)" })
map("x", "<leader>fi", picker("grep_visual"), { desc = "Grep selection" })
map("x", "<leader>fI", picker("grep_visual", fullscreen), { desc = "Grep selection (fullscreen)" })
map("n", "<leader>fc", picker("git_commits"), { desc = "Commits" })
map("n", "<leader>fC", picker("git_commits", { winopts = { fullscreen = true } }), { desc = "Commits (fullscreen)" })
-- In visual mode only the commits touching the selected lines
map({ "n", "x" }, "<leader>fl", picker("git_bcommits"), { desc = "Buffer commits" })
map({ "n", "x" }, "<leader>fL", picker("git_bcommits", { winopts = { fullscreen = true } }), { desc = "Buffer commits (fullscreen)" })
