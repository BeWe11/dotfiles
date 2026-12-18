-- Plugins, managed by vim.pack (built into Neovim 0.12). They are installed to
-- ~/.local/share/nvim/site/pack/core/opt, their exact versions are pinned in
-- nvim-pack-lock.json (keep it committed).
--
--   :PackUpdate  fetch updates, review them, then :write to apply or :quit
--   :PackClean   delete plugins that were removed from this list
local gh = function(repo) return "https://github.com/" .. repo end

-- Local fixes to plugins, in patches/<plugin>.patch: applied once the plugin is
-- installed or updated, taken out before an update so git can check out the
-- new version. A patch that no longer applies says so.
local function patch(plugin, reverse)
  local file = vim.fn.stdpath("config") .. "/patches/" .. plugin.spec.name .. ".patch"
  if not vim.uv.fs_stat(file) then
    return
  end
  local cmd = { "git", "-C", plugin.path, "apply", file }
  if reverse then
    table.insert(cmd, "--reverse")
  end
  local result = vim.system(cmd):wait()
  if result.code ~= 0 and not reverse then
    vim.notify("Could not apply " .. file .. ":\n" .. result.stderr, vim.log.levels.WARN)
  end
end

local patches = vim.api.nvim_create_augroup("PluginPatches", { clear = true })
vim.api.nvim_create_autocmd("PackChangedPre", {
  group = patches,
  callback = function(ev)
    if ev.data.kind == "update" then
      patch(ev.data, true)
    end
  end,
})
vim.api.nvim_create_autocmd("PackChanged", {
  group = patches,
  callback = function(ev)
    if ev.data.kind ~= "delete" then
      patch(ev.data)
    end
  end,
})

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
  gh("nvim-lualine/lualine.nvim"),
  gh("edkolev/tmuxline.vim"),
  gh("HiPhish/rainbow-delimiters.nvim"),

  -- Editing
  gh("windwp/nvim-autopairs"),
  { src = gh("kylechui/nvim-surround"), version = vim.version.range("4") },
  gh("godlygeek/tabular"),
  gh("windwp/nvim-ts-autotag"),
  gh("stevearc/conform.nvim"),

  -- Navigation
  gh("christoomey/vim-tmux-navigator"),
  -- Shows which keys can follow a prefix (<leader>, g, z, ...)
  gh("folke/which-key.nvim"),

  -- Tools
  gh("tpope/vim-fugitive"),
  gh("lewis6991/gitsigns.nvim"),
  -- Syntax colors in fugitive's diffs, set up in lua/plugins/git.lua. 0.4:
  -- main has dropped the file context and the color overrides used there.
  -- patches/diffs.nvim.patch keeps a hunk inside a block comment a comment
  { src = gh("barrettruth/diffs.nvim"), version = vim.version.range("0.4") },
  gh("hat0uma/csvview.nvim"),
  -- JSON schemas for jsonls and yamlls (package.json, GitHub Actions, dbt, ...)
  gh("b0o/SchemaStore.nvim"),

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
