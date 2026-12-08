vim.diagnostic.config({
  virtual_text = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "\239\128\141", -- nf-fa-times
      [vim.diagnostic.severity.WARN] = "\239\129\177", -- nf-fa-warning
      [vim.diagnostic.severity.INFO] = "\239\129\154", -- nf-fa-info_circle
      [vim.diagnostic.severity.HINT] = "\239\131\171", -- nf-fa-lightbulb_o
    },
  },
  update_in_insert = false,
})

-- Show the diagnostics of the line after 'updatetime'
vim.api.nvim_create_autocmd("CursorHold", {
  group = vim.api.nvim_create_augroup("DiagnosticsFloat", { clear = true }),
  callback = function()
    vim.diagnostic.open_float(nil, { focus = false })
  end,
})

vim.keymap.set("n", "<leader>D", vim.diagnostic.setloclist, { desc = "Diagnostics in location list" })
vim.keymap.set("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })
vim.keymap.set("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous diagnostic" })
