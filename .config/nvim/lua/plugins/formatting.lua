-- conform.nvim: format the buffer with <leader>F. Formatters come from the
-- project (node_modules/.bin, the active virtualenv) or $PATH; :ConformInfo
-- shows which ones are available for the current buffer.
local conform = require("conform")

conform.setup({
  formatters_by_ft = {
    -- All listed formatters run, one after the other
    python = { "ruff_organize_imports", "ruff_format" },
    javascript = { "prettier" },
    typescript = { "prettier" },
    html = { "prettier" },
    htmldjango = { "js_beautify_django" },
    sql = { "sqlfluff" },
  },
  formatters = {
    js_beautify_django = {
      command = require("conform.util").from_node_modules("js-beautify"),
      args = { "--type", "html", "--indent-size", "2", "--templating", "django" },
      stdin = true,
    },
    -- sqlfluff exits with 1 when it fixed what it could but violations remain
    sqlfluff = { exit_codes = { 0, 1 } },
  },
  default_format_opts = {
    -- Filetypes without a formatter use the language server, if it can format
    lsp_format = "fallback",
    timeout_ms = 5000,
  },
})

vim.keymap.set("n", "<leader>F", function()
  -- dbt models are formatted by the dbt Fusion language server only
  if #vim.lsp.get_clients({ bufnr = 0, name = "dbt" }) > 0 then
    conform.format({ lsp_format = "prefer", name = "dbt" })
  else
    conform.format()
  end
end, { desc = "Format buffer" })
