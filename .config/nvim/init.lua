vim.g.mapleader = ";"

-- Python host for UltiSnips, a uv venv created by install.sh
vim.g.python3_host_prog = vim.fn.expand("~/dotfiles/.venv/bin/python")
-- Unused providers
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

-- Editor setup without plugins
require("config.options")
require("config.keymaps")
require("config.autocmds")

-- Plugins first, everything below may use them
require("config.plugins")

require("config.diagnostics")
require("config.lsp")
require("dbt")

-- One file per plugin (or group of closely related plugins)
require("plugins.completion")
require("plugins.colorscheme")
require("plugins.statusline")
require("plugins.fzf")
require("plugins.tree")
require("plugins.git")
require("plugins.formatting")
require("plugins.testing")
require("plugins.editing")
require("plugins.syntax")
require("plugins.navigation")
require("plugins.csv")
