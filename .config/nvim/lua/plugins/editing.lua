local map = vim.keymap.set

-- nvim-autopairs: close brackets and quotes, <CR> between a pair opens an
-- indented line (via blink.cmp's <CR> fallback)
local autopairs = require("nvim-autopairs")
local Rule = require("nvim-autopairs.rule")
local cond = require("nvim-autopairs.conds")
autopairs.setup({})
autopairs.add_rules({
  -- Django template tags: {% %}
  Rule("%", "%", "htmldjango"):with_pair(cond.before_text("{")),
})

-- vim-closetag
vim.g.closetag_filenames = "*.html,*.xhtml,*.phtml"

-- vim-unimpaired: center the quickfix entry. Mapped on VimEnter to replace
-- the [q / ]q mappings of unimpaired and Neovim's defaults.
vim.api.nvim_create_autocmd("VimEnter", {
  group = vim.api.nvim_create_augroup("UnimpairedQuickfix", { clear = true }),
  callback = function()
    map("n", "[q", "<Plug>unimpairedQPreviouszz", { remap = true })
    map("n", "]q", "<Plug>unimpairedQNextzz", { remap = true })
  end,
})

-- tabular: align on "=", or on the text under the cursor / the selection
map("n", "<leader>ae", ":Tab /=<CR>")
map("x", "<leader>ae", ":Tab /=<CR>")
map("n", "<leader>ac", 'y :Tab /<C-R>"<CR>')
map("x", "<leader>ac", 'y :Tab /<C-R>"<CR>')
