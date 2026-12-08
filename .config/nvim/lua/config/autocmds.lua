local group = vim.api.nvim_create_augroup("Config", { clear = true })

vim.filetype.add({ extension = { mmd = "markdown" } })

-- Applied after every colorscheme, including the one loaded at startup
vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  callback = function()
    vim.cmd("highlight Comment gui=italic cterm=italic")
    vim.cmd("highlight VertSplit cterm=NONE ctermfg=Green ctermbg=NONE")
  end,
})
