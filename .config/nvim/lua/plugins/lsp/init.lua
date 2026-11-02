local capabilities = require('cmp_nvim_lsp').default_capabilities(vim.lsp.protocol.make_client_capabilities())
--require'lspconfig'.tsserver.setup{capabilities=capabilities}
require'lspconfig'.vuels.setup{capabilities=capabilities}
require'lspconfig'.pyright.setup{
  capabilities = capabilities;
  settings = {
    python = {
      analysis = {
        autoSearchPaths = false,
        autoImportCompletions = false,
        completeFunctionParens = true,
        typeCheckingMode = "off"
      }
    }
  }
}

require'lspconfig'.efm.setup{
    filetypes = {"python"};
    capabilities = capabilities;
}

-- Right after typing "." the dbt server has not re-analyzed the edit yet and
-- only offers SQL functions, which nvim-cmp then keeps filtering. Poll until
-- it offers columns (kind Field) and reopen the completion menu.
local dbt_completion_group = vim.api.nvim_create_augroup('DbtColumnCompletion', { clear = true })
local function complete_columns_after_dot(bufnr)
  vim.api.nvim_clear_autocmds({ group = dbt_completion_group, buffer = bufnr })
  vim.api.nvim_create_autocmd('TextChangedI', {
    group = dbt_completion_group,
    buffer = bufnr,
    callback = function()
      local row, col = unpack(vim.api.nvim_win_get_cursor(0))
      if vim.api.nvim_get_current_line():sub(col, col) ~= '.' then return end
      local client = vim.lsp.get_clients({ bufnr = bufnr, name = 'dbt' })[1]
      if not client then return end

      local tries = 0
      local function poll()
        tries = tries + 1
        -- Stop once the user left insert mode, the line or the "." is gone
        local cur_row = vim.api.nvim_win_get_cursor(0)[1]
        if vim.api.nvim_get_mode().mode ~= 'i' or vim.api.nvim_get_current_buf() ~= bufnr
            or cur_row ~= row or vim.api.nvim_get_current_line():sub(col, col) ~= '.' then
          return
        end
        local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
        client:request('textDocument/completion', params, function(err, result)
          local items = result and (result.items or result) or {}
          if not err and items[1] and items[1].kind == vim.lsp.protocol.CompletionItemKind.Field then
            require('cmp').complete()
          elseif tries < 15 then
            vim.defer_fn(poll, 200)
          end
        end, bufnr)
      end
      vim.defer_fn(poll, 200)
    end,
  })
end

local dbt_cte_preview = require("plugins/lsp/dbt_cte_preview")

-- dbt Fusion language server, only started inside a dbt project
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'sql', 'yaml' },
  callback = function(args)
    -- Not for scratch buffers like the CTE preview query
    if vim.bo[args.buf].buftype ~= '' then return end
    local root = vim.fs.root(args.buf, 'dbt_project.yml')
    if not root then
      if args.match == 'sql' then dbt_cte_preview.attach_plain(args.buf) end
      return
    end
    vim.lsp.start({
      name = 'dbt',
      -- strict enables column-level features (column completion, go-to and hover)
      cmd = { vim.fn.expand('~/.local/bin/dbt'), 'lsp', '--project-dir', root, '--static-analysis', 'strict' },
      root_dir = root,
      capabilities = capabilities,
      handlers = dbt_cte_preview.handlers,
    })
    if args.match == 'sql' then
      complete_columns_after_dot(args.buf)
      dbt_cte_preview.attach(args.buf)
    end
  end,
})

require("plugins/lsp/definition_in_tab_callbacks")

vim.keymap.set('n', '<leader>R', dbt_cte_preview.new_query, { desc = 'sql: preview a new query' })

vim.cmd[[
nnoremap <silent> gd        <cmd> lua vim.lsp.buf.definition()<CR>
nnoremap <silent> K         <cmd> lua vim.lsp.buf.hover()<CR>
nnoremap <silent> <c-]>     <cmd> lua vim.lsp.buf.implementation()<CR>
nnoremap <silent> <c-k>     <cmd> lua vim.lsp.buf.signature_help()<CR>
nnoremap <silent> 1gD       <cmd> lua vim.lsp.buf.type_definition()<CR>
nnoremap <silent> gr        <cmd> lua vim.lsp.buf.references()<CR>
nnoremap <silent> g0        <cmd> lua vim.lsp.buf.document_symbol()<CR>
nnoremap <silent> gW        <cmd> lua vim.lsp.buf.workspace_symbol()<CR>
nnoremap <silent> gD        <cmd> lua vim.lsp.buf.declaration()<CR>
]]
