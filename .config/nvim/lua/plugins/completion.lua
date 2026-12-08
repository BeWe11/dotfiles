local lspkind = require('lspkind')

local cmp = require'cmp'
cmp.setup({
formatting = {
    format = lspkind.cmp_format({
        mode = 'symbol_text', -- show only symbol annotations
        preset = 'default',
        maxwidth = 50,
      })
    },
    snippet = {
      expand = function(args)
        vim.snippet.expand(args.body)
      end,
    },
    -- <Tab> / <S-Tab>: select in the completion menu, else jump between the
    -- fields of an expanded LSP snippet (e.g. function arguments)
    mapping = {
      ["<Tab>"] = cmp.mapping({
          c = function()
              if cmp.visible() then
                  cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
              else
                  cmp.complete()
              end
          end,
          i = function(fallback)
              if cmp.visible() then
                  cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
              elseif vim.snippet.active({ direction = 1 }) then
                  vim.snippet.jump(1)
              else
                  fallback()
              end
          end,
          s = function(fallback)
              if vim.snippet.active({ direction = 1 }) then
                  vim.snippet.jump(1)
              else
                  fallback()
              end
          end
      }),
      ["<S-Tab>"] = cmp.mapping({
          c = function()
              if cmp.visible() then
                  cmp.select_prev_item({ behavior = cmp.SelectBehavior.Insert })
              else
                  cmp.complete()
              end
          end,
          i = function(fallback)
              if cmp.visible() then
                  cmp.select_prev_item({ behavior = cmp.SelectBehavior.Insert })
              elseif vim.snippet.active({ direction = -1 }) then
                  vim.snippet.jump(-1)
              else
                  fallback()
              end
          end,
          s = function(fallback)
              if vim.snippet.active({ direction = -1 }) then
                  vim.snippet.jump(-1)
              else
                  fallback()
              end
          end
      }),
      ['<C-Space>'] = cmp.mapping(cmp.mapping.complete(), { 'i', 'c' }),
      ['<CR>'] = cmp.mapping.confirm({ select = false }),
    },
    sources = cmp.config.sources({
      { name = 'nvim_lsp' },
    }, {
      { name = 'buffer' },
    })
})

-- Use buffer source for `/` (if you enabled `native_menu`, this won't work anymore).
cmp.setup.cmdline('/', {
sources = {
  { name = 'buffer' }
}
})

-- Use cmdline & path source for ':' (if you enabled `native_menu`, this won't work anymore).
cmp.setup.cmdline(':', {
sources = cmp.config.sources({
  { name = 'path' }
}, {
  { name = 'cmdline' }
})
})

-- Set completion colors
vim.cmd [[
" gray
highlight! CmpItemAbbrDeprecated guibg=NONE gui=strikethrough guifg=#808080
" light blue
highlight! CmpItemAbbrMatch guibg=NONE guifg=#0184bc
highlight! CmpItemAbbrMatchFuzzy guibg=NONE guifg=#0184bc
" light blue
highlight! CmpItemKindInterface guibg=NONE guifg=#4078f2
highlight! CmpItemKindText guibg=NONE guifg=#4078f2
" blue
highlight! CmpItemKindFunction guibg=NONE guifg=#4078f2
highlight! CmpItemKindMethod guibg=NONE guifg=#4078f2
" purple
highlight! CmpItemKindClass guibg=NONE guifg=#a626a4
" orange
highlight! CmpItemKindConstant guibg=NONE guifg=#d75f00
" yellow
highlight! CmpItemKindModule guibg=NONE guifg=#c18401
" red
highlight! CmpItemKindVariable guibg=NONE guifg=#ca1243
" front
highlight! CmpItemKindKeyword guibg=NONE guifg=#D4D4D4
highlight! CmpItemKindProperty guibg=NONE guifg=#D4D4D4
highlight! CmpItemKindUnit guibg=NONE guifg=#D4D4D4
]]
