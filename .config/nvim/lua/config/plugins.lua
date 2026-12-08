-- Plugins, managed by vim.pack (built into Neovim 0.12). They are installed to
-- ~/.local/share/nvim/site/pack/core/opt, their exact versions are pinned in
-- nvim-pack-lock.json (keep it committed).
--
--   :PackUpdate  fetch updates, review them, then :write to apply or :quit
--   :PackClean   delete plugins that were removed from this list
local gh = function(repo) return "https://github.com/" .. repo end

vim.pack.add({
  -- LSP and completion
  gh("neovim/nvim-lspconfig"),
  -- Release tags come with a prebuilt binary for the fuzzy matcher
  { src = gh("saghen/blink.cmp"), version = vim.version.range("1") },

  -- Finding files. fzf-lua runs the fzf binary from Homebrew
  gh("ibhagwan/fzf-lua"),
  gh("nvim-tree/nvim-web-devicons"),
  gh("nvim-tree/nvim-tree.lua"),

  -- Look
  gh("chriskempson/base16-vim"),
  gh("vim-airline/vim-airline"),
  gh("vim-airline/vim-airline-themes"),
  gh("edkolev/tmuxline.vim"),
  gh("HiPhish/rainbow-delimiters.nvim"),

  -- Editing
  gh("windwp/nvim-autopairs"),
  gh("tpope/vim-surround"),
  gh("tpope/vim-unimpaired"),
  gh("michaeljsmith/vim-indent-object"),
  gh("nelstrom/vim-visual-star-search"),
  gh("godlygeek/tabular"),
  gh("alvan/vim-closetag"),
  gh("stevearc/conform.nvim"),

  -- Navigation
  gh("christoomey/vim-tmux-navigator"),
  gh("vim-scripts/ingo-library"),
  gh("vim-scripts/EnhancedJumps"),

  -- Tools
  gh("tpope/vim-fugitive"),
  gh("tpope/vim-eunuch"),
  gh("vim-test/vim-test"),
  gh("hat0uma/csvview.nvim"),

  -- Languages. nvim-treesitter installs the Tree-sitter parsers (built with
  -- the tree-sitter CLI from Homebrew), Neovim does the highlighting
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  gh("Vimjas/vim-python-pep8-indent"),
}, { confirm = false })

vim.api.nvim_create_user_command("PackUpdate", function()
  vim.pack.update()
end, { desc = "Update plugins (review, then :write)" })

vim.api.nvim_create_user_command("PackClean", function()
  local unused = vim.iter(vim.pack.get())
    :filter(function(plugin) return not plugin.active end)
    :map(function(plugin) return plugin.spec.name end)
    :totable()
  if #unused == 0 then
    return vim.notify("No unused plugins")
  end
  if vim.fn.confirm("Delete " .. table.concat(unused, ", ") .. "?", "&Yes\n&No", 2) == 1 then
    vim.pack.del(unused)
  end
end, { desc = "Delete plugins no longer in lua/config/plugins.lua" })
