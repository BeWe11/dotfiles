-- base16 colorschemes with a dark and a light profile, switched with F6 or
-- :Profile. The iTerm2 profile follows, and the choice is kept in
-- ~/.vimprofilename.
vim.g.base16colorspace = 256
vim.env.BAT_THEME = "base16"

local themes = { dark = "base16-onedark", light = "base16-one-light" }

-- Diffs like GitHub: changed lines keep their syntax colors on a green or red
-- background (base16-vim paints their text green or red instead), changed
-- words a stronger one. The dark tints are GitHub dark's: its green and red
-- laid over the background at the same strength (lines 15% green, 10% red),
-- words at 30% instead of 40% so the dim comments stay readable. The light
-- ones are GitHub's. Line and word groups are shared by the side-by-side
-- diffs and diffs.nvim (lua/plugins/git.lua); DiffAdd and the others color
-- the diffs those don't handle.
local diff_tints = {
  ["base16-onedark"] = {
    add = "#293d36", add_word = "#2a4f39",
    delete = "#3d3036", delete_word = "#66373a",
    change = "#2a3648", change_word = "#2d4970",
  },
  ["base16-one-light"] = {
    add = "#dafbe1", add_word = "#aceebb",
    delete = "#ffebe9", delete_word = "#ffcecb",
    change = "#ddf4ff", change_word = "#b6e3ff",
  },
}

local function diff_colors()
  local tint = diff_tints[vim.g.colors_name]
  if not tint then
    return
  end
  local set = function(group, hl) vim.api.nvim_set_hl(0, group, hl) end
  set("DiffLineAdd", { bg = tint.add })
  set("DiffWordAdd", { bg = tint.add_word })
  set("DiffLineDelete", { bg = tint.delete })
  set("DiffWordDelete", { bg = tint.delete_word })
  -- The gap opposite lines only the other side has, hatched (fillchars)
  set("DiffFiller", { fg = "#" .. vim.g.base16_gui02 })
  set("DiffAdd", { bg = tint.add })
  set("DiffDelete", { bg = tint.delete })
  set("DiffChange", { bg = tint.change })
  set("DiffText", { bg = tint.change_word })
end

-- Italic comments and the diff colors, applied after every colorscheme change
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("ColorschemeTweaks", { clear = true }),
  callback = function()
    vim.cmd("highlight Comment gui=italic cterm=italic")
    diff_colors()
  end,
})
local profile_file = vim.fn.expand("~/.vimprofilename")

local function write_profile(name)
  vim.fn.writefile({ name }, profile_file)
end

local function read_profile()
  if vim.fn.filereadable(profile_file) == 1 then
    return vim.fn.readfile(profile_file)[1]
  end
  write_profile("dark")
  return "dark"
end

local function load_profile(name)
  -- Switch the iTerm2 profile, wrapped so tmux passes it through
  vim.fn.chansend(vim.v.stderr, "\027Ptmux;\027\027]1337;SetProfile=" .. name .. "\027\027\\\\\027\\")
  if themes[name] then
    vim.cmd.colorscheme(themes[name])
  end
  write_profile(name)
end

load_profile(read_profile())

local function toggle_profile()
  load_profile(read_profile() == "dark" and "light" or "dark")
end

vim.keymap.set("", "<F6>", toggle_profile, { silent = true, desc = "Switch dark/light profile" })

-- :Profile toggles, :Profile dark / :Profile light pick one
vim.api.nvim_create_user_command("Profile", function(opts)
  if opts.args == "" then
    toggle_profile()
  elseif themes[opts.args] then
    load_profile(opts.args)
  else
    vim.notify("Unknown profile " .. opts.args .. ", use dark or light", vim.log.levels.ERROR)
  end
end, {
  nargs = "?",
  complete = function() return vim.tbl_keys(themes) end,
  desc = "Switch dark/light profile",
})
