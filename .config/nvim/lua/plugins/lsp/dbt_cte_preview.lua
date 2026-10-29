-- The dbt server sends "Preview CTE" code lenses, but their command
-- dbt.previewCte is implemented by the VS Code extension. Its arguments point
-- into the compiled model: the bytes up to compiled_stop are the WITH clause,
-- cut off right before the CTE's closing paren.
--
-- The preview tab shows that query on top, where it can be edited and run
-- again with <leader>r, and its result below.
local M = {}

local preview = { bin = nil, root = nil, query_buf = nil, result_buf = nil, run = 0 }
local run_query

local function preview_buffer(key, name, filetype)
  local buf = preview[key]
  if buf and vim.api.nvim_buf_is_valid(buf) then return buf end
  buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = 'hide'
  vim.api.nvim_buf_set_name(buf, name)
  if filetype then vim.bo[buf].filetype = filetype end
  vim.keymap.set('n', '<leader>r', function() run_query() end, { buffer = buf, desc = 'dbt: run preview query' })
  vim.keymap.set('n', 'q', function() pcall(vim.cmd.tabclose) end, { buffer = buf, nowait = true })
  preview[key] = buf
  return buf
end

-- With csv the lines are shown as a table, otherwise as plain text (messages
-- and errors)
local function set_result(lines, csv)
  local buf = preview_buffer('result_buf', 'dbt preview result')
  local csvview = require('csvview')
  if csvview.is_enabled(buf) then csvview.disable(buf) end
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  if csv then csvview.enable(buf, { parser = { delimiter = ',' }, view = { header_lnum = 1 } }) end
end

-- Shows the preview tab, reusing it while it is still open
local function open_preview()
  local query_buf = preview_buffer('query_buf', 'dbt preview query', 'sql')
  local result_buf = preview_buffer('result_buf', 'dbt preview result')
  local query_win = vim.fn.win_findbuf(query_buf)[1]
  if query_win then
    vim.api.nvim_set_current_win(query_win)
  else
    vim.cmd('tab sbuffer ' .. query_buf)
    query_win = vim.api.nvim_get_current_win()
  end
  if vim.fn.bufwinid(result_buf) == -1 then
    local result_win = vim.api.nvim_open_win(result_buf, false, { split = 'below', win = query_win })
    vim.wo[result_win].wrap = false
    vim.api.nvim_win_set_height(query_win, 15)
  end
end

run_query = function()
  local query_buf = preview_buffer('query_buf', 'dbt preview query', 'sql')
  local sql = table.concat(vim.api.nvim_buf_get_lines(query_buf, 0, -1, false), '\n')
  preview.run = preview.run + 1
  local run = preview.run
  set_result({ 'Running...' })
  vim.system(
    { preview.bin, 'show', '--project-dir', preview.root, '--inline', sql, '--limit', '500', '--output', 'csv', '--quiet' },
    { cwd = preview.root, text = true },
    vim.schedule_wrap(function(res)
      -- A newer run already replaced this one
      if run ~= preview.run then return end
      if res.code ~= 0 then
        return set_result(vim.split(vim.trim(res.stdout .. res.stderr), '\n'))
      end
      -- Without rows dbt prints no header either
      local csv = res.stdout:gsub('\n+$', '')
      if csv == '' then return set_result({ '0 rows.' }) end
      -- One line per row: show line breaks inside quoted values as ↵. Split at
      -- quotes, every second part is inside one ("" escapes split twice).
      local parts = vim.split(csv, '"', { plain = true })
      for i = 2, #parts, 2 do parts[i] = parts[i]:gsub('\r?\n', '↵') end
      csv = table.concat(parts, '"')
      set_result(vim.split(csv, '\n'), true)
    end)
  )
end

-- The project and dbt binary of the language server the preview came from
local function use_client(client)
  preview.bin = client.config.cmd[1]
  preview.root = client.root_dir
end

-- With open the preview tab is shown, otherwise only its contents change, so
-- results arriving later or after closing the tab do not pull you over there
local function preview_cte(cte, open)
  local file = io.open(cte.compiled_path, 'rb')
  if not file then
    return vim.notify('dbt: compiled model not found: ' .. cte.compiled_path, vim.log.levels.ERROR)
  end
  local compiled = file:read('*a')
  file:close()
  local name = cte.name:lower()
  local body = compiled:sub(cte.compiled_start + 1, cte.compiled_stop):gsub('%s+$', '')
  local lines = vim.split(body .. '\n)\n\nSELECT * FROM ' .. name, '\n')

  local query_buf = preview_buffer('query_buf', 'dbt preview query', 'sql')
  vim.api.nvim_buf_set_lines(query_buf, 0, -1, false, lines)
  if open then open_preview() end

  -- Fold away the CTEs before the previewed one
  local cte_line
  for i, line in ipairs(lines) do
    if line:lower():match('^%s*' .. vim.pesc(name) .. '%s+as%s*%(') then cte_line = i end
  end
  for _, win in ipairs(vim.fn.win_findbuf(query_buf)) do
    vim.api.nvim_win_call(win, function()
      vim.wo.foldmethod = 'manual'
      vim.cmd('normal! zE')
      if cte_line and cte_line > 1 then vim.cmd('1,' .. (cte_line - 1) .. 'fold') end
      vim.api.nvim_win_set_cursor(win, { #lines, 0 })
    end)
  end

  run_query()
end

vim.lsp.commands['dbt.previewCte'] = function(command, ctx)
  use_client(vim.lsp.get_client_by_id(ctx.client_id))
  preview_cte(command.arguments[2], true)
end

-- Saving recompiles the model, which moves the CTE offsets. Until the
-- recompile has started the server still answers with the old lenses, and
-- after that with none until it is done, so wait for the start, then poll.
local waiting_for_compile = {}

local function preview_cte_under_cursor(bufnr)
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = 'dbt' })[1]
  if not client then return vim.notify('dbt: language server not running', vim.log.levels.WARN) end
  use_client(client)
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local modified = vim.bo[bufnr].modified

  local tries = 0
  local function request_lenses()
    tries = tries + 1
    local params = { textDocument = vim.lsp.util.make_text_document_params(bufnr) }
    client:request('textDocument/codeLens', params, function(err, lenses)
      lenses = not err and lenses or {}
      if #lenses == 0 and tries < 40 then return vim.defer_fn(request_lenses, 500) end
      local cte
      for _, lens in ipairs(lenses) do
        if lens.command and lens.command.command == 'dbt.previewCte' and lens.range.start.line <= row
            and (not cte or lens.range.start.line > cte.range.start.line) then
          cte = lens
        end
      end
      if not cte then return vim.notify('dbt: no CTE at cursor', vim.log.levels.WARN) end
      -- After a save the tab is already open and you may have left it
      preview_cte(cte.command.arguments[2], not modified)
    end, bufnr)
  end

  if modified then
    local started = false
    local function start()
      if started then return end
      started = true
      request_lenses()
    end
    table.insert(waiting_for_compile, start)
    vim.cmd('silent write')
    open_preview()
    set_result({ 'Waiting for dbt to compile...' })
    -- In case the save did not trigger a compile
    vim.defer_fn(start, 5000)
  else
    request_lenses()
  end
end

-- Handlers for the dbt language server config
M.handlers = {
  ['dbt/lspCompileStart'] = function()
    local waiters = waiting_for_compile
    waiting_for_compile = {}
    for _, waiter in ipairs(waiters) do waiter() end
  end,
  -- nvim 0.11 ignores this request, but lenses only exist after a compile
  ['workspace/codeLens/refresh'] = function(_, _, ctx)
    for bufnr in pairs(vim.lsp.get_client_by_id(ctx.client_id).attached_buffers) do
      vim.lsp.codelens.refresh({ bufnr = bufnr })
    end
    return vim.NIL
  end,
}

-- Sets up a dbt model buffer
function M.attach(bufnr)
  vim.keymap.set('n', '<leader>r', function() preview_cte_under_cursor(bufnr) end,
    { buffer = bufnr, desc = 'dbt: preview CTE under cursor' })
end

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == 'dbt' then
      vim.lsp.codelens.refresh({ bufnr = args.buf })
    end
  end,
})

return M
