-- Table view for CSV, toggled with :CsvViewToggle (the dbt CTE preview enables
-- it for its results)
require('csvview').setup({
  view = {
    display_mode = 'border',
  },
})

-- csvview's own keymaps option maps into whichever buffer is current once the
-- (asynchronous) parse is done, which is wrong for buffers enabled in the
-- background, so map into the attached buffer instead
local keymaps = {
  -- Select a field with if / af, jump between fields with <Tab> / <S-Tab>
  { 'textobject_field_inner', 'if', { 'o', 'x' } },
  { 'textobject_field_outer', 'af', { 'o', 'x' } },
  { 'jump_next_field_end', '<Tab>', { 'n', 'v' } },
  { 'jump_prev_field_end', '<S-Tab>', { 'n', 'v' } },
}
local group = vim.api.nvim_create_augroup('CsvViewKeymaps', { clear = true })
vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'CsvViewAttach',
  callback = function(args)
    local actions = require('csvview.config').options.actions
    for _, map in ipairs(keymaps) do
      local action, lhs, mode = unpack(map)
      vim.keymap.set(mode, lhs, actions[action][1], { buffer = args.data, desc = actions[action].desc })
    end
    -- The sticky header covers the top two lines (header and separator) and
    -- hides while the cursor is on them, so scroll before it gets there
    for _, win in ipairs(vim.fn.win_findbuf(args.data)) do
      vim.wo[win][0].scrolloff = 2
    end
  end,
})
vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'CsvViewDetach',
  callback = function(args)
    for _, map in ipairs(keymaps) do
      pcall(vim.keymap.del, map[3], map[2], { buffer = args.data })
    end
  end,
})
