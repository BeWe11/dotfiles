vim.diagnostic.config({
  virtual_text = false,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = '\239\128\141', -- nf-fa-times
      [vim.diagnostic.severity.WARN] = '\239\129\177',  -- nf-fa-warning
      [vim.diagnostic.severity.INFO] = '\239\159\187',
      [vim.diagnostic.severity.HINT] = '\239\159\149',
    },
  },
  update_in_insert = false,
})

vim.cmd [[
set updatetime=750

" Set completeopt to have a better completion experience
set completeopt=menu,menuone,noselect

autocmd CursorHold * lua vim.diagnostic.open_float(nil, {focus = false})
set signcolumn=yes

function OpenDiagnostics()
    lua vim.diagnostic.setloclist()
endfunction
nnoremap <leader>D :call OpenDiagnostics()<CR>
nnoremap ]d <cmd>lua vim.diagnostic.jump({ count = 1, float = true })<CR>
nnoremap [d <cmd>lua vim.diagnostic.jump({ count = -1, float = true })<CR>
]]
