-- base16 colorschemes with a dark and a light profile, switched with F6. The
-- iTerm2 profile follows, and the choice is kept in ~/.vimprofilename.
vim.g.base16colorspace = 256
vim.env.BAT_THEME = "base16"

local themes = { dark = "base16-onedark", light = "base16-one-light" }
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

vim.keymap.set("", "<F6>", function()
  load_profile(read_profile() == "dark" and "light" or "dark")
end, { silent = true, desc = "Switch dark/light profile" })
