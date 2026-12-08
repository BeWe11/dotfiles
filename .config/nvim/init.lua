-- Python host for UltiSnips, a uv venv created by install.sh
vim.g.python3_host_prog = vim.fn.expand("~/dotfiles/.venv/bin/python")
-- Unused providers
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.mapleader = ";"

require("plugins")
