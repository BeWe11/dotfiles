-- Tree-sitter: nvim-treesitter installs the parsers (compiled locally with the
-- tree-sitter CLI, :TSUpdate after updating the plugin), Neovim highlights.
-- Neovim already ships parsers for lua, markdown, vim, vimdoc and query.
require("nvim-treesitter").install({
  "bash",
  "css",
  "diff", -- diffs.nvim reads diffs with it
  "html",
  "htmldjango",
  "jinja",
  "javascript",
  "json",
  "python",
  "sql",
  "toml",
  "tsx",
  "typescript",
  "yaml",
})

-- Highlight with Tree-sitter wherever a parser exists, other filetypes keep
-- the regex syntax. dbt models are Jinja templates: the Jinja parser reads
-- them and hands the text around the tags to the SQL parser as one document
-- (after/queries/jinja/injections.scm), plain SQL alone breaks on {{ }}.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
  callback = function(args)
    local lang
    if args.match == "sql" and vim.fs.root(args.buf, "dbt_project.yml") then
      lang = "jinja"
    end
    pcall(vim.treesitter.start, args.buf, lang)
  end,
})

-- rainbow-delimiters.nvim colors brackets by nesting level wherever
-- Tree-sitter is active, it needs no setup
