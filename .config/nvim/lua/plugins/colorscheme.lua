-- base16 colorschemes (tinted-vim) with a dark and a light profile, switched with F6. The
-- iTerm2 profile follows, and the choice is kept in ~/.vimprofilename.
vim.g.tinted_colorspace = 256
vim.env.BAT_THEME = "base16"

local themes = { dark = "base16-onedark", light = "base16-one-light" }

-- Changes to tinted-vim's colors, like VS Code's themes and One Dark Pro:
-- attributes (self.screen) in the color of variables instead of grey, self /
-- this in the color of types
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("ColorschemeTweaks", { clear = true }),
  callback = function()
    vim.api.nvim_set_hl(0, "@variable.member", { link = "@variable" })
    local type_color = vim.api.nvim_get_hl(0, { name = "Type", link = false }).fg
    vim.api.nvim_set_hl(0, "@variable.builtin", { fg = type_color, italic = true })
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
