local map = vim.keymap.set

-- nvim-autopairs: close brackets and quotes, <CR> between a pair opens an
-- indented line (via blink.cmp's <CR> fallback)
local autopairs = require("nvim-autopairs")
local Rule = require("nvim-autopairs.rule")
local cond = require("nvim-autopairs.conds")
autopairs.setup({})
autopairs.add_rules({
  -- Django template tags: {% %}. Typing the closing % steps over the inserted
  -- one (custom rules don't move without a condition)
  Rule("%", "%", "htmldjango"):with_pair(cond.before_text("{")):with_move(cond.done()),
})

-- nvim-ts-autotag: close HTML tags on typing ">", and rename the closing tag
-- along with the opening one (HTML, Django templates, JSX/TSX, via Tree-sitter)
require("nvim-ts-autotag").setup()

-- tabular: align on "=", or on the text under the cursor / the selection
map({ "n", "x" }, "<leader>ae", ":Tab /=<CR>", { desc = "Align on =" })
map("n", "<leader>ac", 'y :Tab /<C-R>"<CR>', { desc = "Align on the character under the cursor" })
map("x", "<leader>ac", 'y :Tab /<C-R>"<CR>', { desc = "Align on the selection" })
