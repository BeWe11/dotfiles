local opt = vim.opt

-- Indentation and text width
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.textwidth = 79
opt.colorcolumn = "80"
opt.wrap = false
opt.formatoptions:remove("t") -- do not automatically wrap text when typing
opt.showmatch = true

-- UI
opt.number = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.lazyredraw = true
opt.splitright = true
opt.mouse = "a"
opt.fillchars:append({ vert = " ", diff = "╱" }) -- diff: hatched gaps in diffs

-- Behaviour
opt.autowrite = true
opt.updatetime = 750 -- also the delay of the diagnostics float on CursorHold
opt.ttimeoutlen = 0
opt.completeopt = { "menu", "menuone", "noselect" }

-- Mermaid diagrams (.mmd) are edited as Markdown
vim.filetype.add({ extension = { mmd = "markdown" } })
