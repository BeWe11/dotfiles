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
  gh("hrsh7th/nvim-cmp"),
  gh("hrsh7th/cmp-nvim-lsp"),
  gh("hrsh7th/cmp-buffer"),
  gh("hrsh7th/cmp-path"),
  gh("hrsh7th/cmp-cmdline"),
  gh("onsails/lspkind.nvim"),

  -- Snippets
  gh("SirVer/ultisnips"),
  gh("quangnguyen30192/cmp-nvim-ultisnips"),
  gh("honza/vim-snippets"),

  -- Finding files. The fzf binary comes from Homebrew, this is only its Vim
  -- plugin, which fzf.vim builds on
  gh("junegunn/fzf"),
  gh("junegunn/fzf.vim"),
  gh("nvim-tree/nvim-web-devicons"),
  gh("nvim-tree/nvim-tree.lua"),

  -- Look
  gh("chriskempson/base16-vim"),
  gh("vim-airline/vim-airline"),
  gh("vim-airline/vim-airline-themes"),
  gh("edkolev/tmuxline.vim"),
  gh("kien/rainbow_parentheses.vim"),

  -- Editing
  gh("jiangmiao/auto-pairs"),
  gh("preservim/nerdcommenter"),
  gh("tpope/vim-surround"),
  gh("tpope/vim-unimpaired"),
  gh("michaeljsmith/vim-indent-object"),
  gh("nelstrom/vim-visual-star-search"),
  gh("godlygeek/tabular"),
  gh("alvan/vim-closetag"),
  gh("sbdchd/neoformat"),

  -- Navigation
  gh("christoomey/vim-tmux-navigator"),
  gh("vim-scripts/ingo-library"),
  gh("vim-scripts/EnhancedJumps"),
  gh("ggandor/lightspeed.nvim"),

  -- Tools
  gh("tpope/vim-fugitive"),
  gh("tpope/vim-eunuch"),
  gh("vim-test/vim-test"),
  gh("hat0uma/csvview.nvim"),

  -- Languages
  gh("vim-python/python-syntax"),
  gh("Vimjas/vim-python-pep8-indent"),
  gh("leafgarland/typescript-vim"),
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
