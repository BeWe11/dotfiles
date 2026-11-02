-- The dbt server sends "Preview CTE" code lenses, but their command
-- dbt.previewCte is implemented by the VS Code extension. Its arguments point
-- into the compiled model: the bytes up to compiled_stop are the WITH clause,
-- cut off right before the CTE's closing paren.
--
-- Every preview opens its own tab, with the query on top, where it can be
-- edited and run again with <leader>r, and its result below. In plain SQL
-- files outside a dbt project <leader>r previews the statement under the
-- cursor, and <leader>R opens a tab with an empty query anywhere.
local M = {}

-- Queries always run through dbt show. Outside a dbt project they use the
-- project of the last preview, or else this one.
local default_project = '~/projects/teveo-dbt-repository'
local default_bin = '~/.local/bin/dbt'

local last = { bin = nil, root = nil }
local previews = 0

-- Closing the tab wipes its buffers
local function scratch_buffer(name, filetype)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = 'wipe'
  vim.api.nvim_buf_set_name(buf, name)
  if filetype then vim.bo[buf].filetype = filetype end
  return buf
end

-- With csv the lines are shown as a table, otherwise as plain text (messages
-- and errors)
local function set_result(preview, lines, csv)
  local buf = preview.result_buf
  if not vim.api.nvim_buf_is_valid(buf) then return end
  local csvview = require('csvview')
  if csvview.is_enabled(buf) then csvview.disable(buf) end
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  if csv then csvview.enable(buf, { parser = { delimiter = ',' }, view = { header_lnum = 1 } }) end
end

local function run_query(preview)
  if not vim.api.nvim_buf_is_valid(preview.query_buf) then return end
  local sql = table.concat(vim.api.nvim_buf_get_lines(preview.query_buf, 0, -1, false), '\n')
  preview.run = preview.run + 1
  local run = preview.run
  set_result(preview, { 'Running...' })
  vim.system(
    { preview.bin, 'show', '--project-dir', preview.root, '--inline', sql, '--limit', '500', '--output', 'csv', '--quiet' },
    { cwd = preview.root, text = true },
    vim.schedule_wrap(function(res)
      -- A newer run already replaced this one
      if run ~= preview.run then return end
      if res.code ~= 0 then
        return set_result(preview, vim.split(vim.trim(res.stdout .. res.stderr), '\n'))
      end
      -- Without rows dbt prints no header either
      local csv = res.stdout:gsub('\n+$', '')
      if csv == '' then return set_result(preview, { '0 rows.' }) end
      -- One line per row: show line breaks inside quoted values as ↵. Split at
      -- quotes, every second part is inside one ("" escapes split twice).
      local parts = vim.split(csv, '"', { plain = true })
      for i = 2, #parts, 2 do parts[i] = parts[i]:gsub('\r?\n', '↵') end
      csv = table.concat(parts, '"')
      set_result(preview, vim.split(csv, '\n'), true)
    end)
  )
end

-- Opens a new preview tab whose queries run with the dbt binary in the
-- project at root
local function new_preview(bin, root)
  last.bin, last.root = bin, root
  previews = previews + 1
  local preview = { bin = bin, root = root, run = 0 }
  preview.query_buf = scratch_buffer('dbt preview query ' .. previews, 'sql')
  preview.result_buf = scratch_buffer('dbt preview result ' .. previews)
  for _, buf in ipairs({ preview.query_buf, preview.result_buf }) do
    vim.keymap.set('n', '<leader>r', function() run_query(preview) end, { buffer = buf, desc = 'dbt: run preview query' })
    vim.keymap.set('n', 'q', function() pcall(vim.cmd.tabclose) end, { buffer = buf, nowait = true })
  end
  vim.cmd('tab sbuffer ' .. preview.query_buf)
  local query_win = vim.api.nvim_get_current_win()
  local result_win = vim.api.nvim_open_win(preview.result_buf, false, { split = 'below', win = query_win })
  vim.wo[result_win].wrap = false
  vim.api.nvim_win_set_height(query_win, 15)
  return preview
end

-- The dbt project the buffer belongs to, otherwise the one of the last preview
local function project_of(bufnr)
  local root = vim.bo[bufnr].buftype == '' and vim.fs.root(bufnr, 'dbt_project.yml')
  return last.bin or vim.fn.expand(default_bin), root or last.root or vim.fn.expand(default_project)
end

-- Puts the lines into the query buffer, with the ones before fold_until
-- folded away. This does not switch tabs, so results arriving later do not
-- pull you over there.
local function show_query(preview, lines, fold_until)
  vim.api.nvim_buf_set_lines(preview.query_buf, 0, -1, false, lines)
  for _, win in ipairs(vim.fn.win_findbuf(preview.query_buf)) do
    vim.api.nvim_win_call(win, function()
      vim.wo.foldmethod = 'manual'
      vim.cmd('normal! zE')
      if fold_until and fold_until > 1 then vim.cmd('1,' .. (fold_until - 1) .. 'fold') end
      vim.api.nvim_win_set_cursor(win, { #lines, 0 })
    end)
  end
end

local function preview_cte(preview, cte)
  -- The tab was closed while waiting for a compile
  if not vim.api.nvim_buf_is_valid(preview.query_buf) then return end
  local file = io.open(cte.compiled_path, 'rb')
  if not file then
    return set_result(preview, { 'dbt: compiled model not found: ' .. cte.compiled_path })
  end
  local compiled = file:read('*a')
  file:close()
  local name = cte.name:lower()
  local body = compiled:sub(cte.compiled_start + 1, cte.compiled_stop):gsub('%s+$', '')
  local lines = vim.split(body .. '\n)\n\nSELECT * FROM ' .. name, '\n')

  -- Fold away the CTEs before the previewed one
  local cte_line
  for i, line in ipairs(lines) do
    if line:lower():match('^%s*' .. vim.pesc(name) .. '%s+as%s*%(') then cte_line = i end
  end
  show_query(preview, lines, cte_line)
  run_query(preview)
end

-- The statement under the cursor in a plain SQL buffer, which ends at the
-- next line ending with ";", without that ";"
local function statement_under_cursor()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local first, last_line = 1, #lines
  for i = row - 1, 1, -1 do
    if lines[i]:match(';%s*$') then first = i + 1; break end
  end
  for i = row, #lines do
    if lines[i]:match(';%s*$') then last_line = i; break end
  end
  local statement = vim.list_slice(lines, first, last_line)
  if #statement > 0 then statement[#statement] = (statement[#statement]:gsub(';%s*$', '')) end
  while statement[1] and statement[1]:match('^%s*$') do table.remove(statement, 1) end
  while statement[1] and statement[#statement]:match('^%s*$') do table.remove(statement) end
  return statement
end

local function preview_statement_under_cursor(bufnr)
  local lines = statement_under_cursor()
  if #lines == 0 then return vim.notify('sql: no query at cursor', vim.log.levels.WARN) end
  local preview = new_preview(project_of(bufnr))
  show_query(preview, lines)
  run_query(preview)
end

-- Opens a preview tab with an empty query to write your own
function M.new_query()
  new_preview(project_of(vim.api.nvim_get_current_buf()))
  vim.cmd.startinsert()
end

vim.lsp.commands['dbt.previewCte'] = function(command, ctx)
  local client = vim.lsp.get_client_by_id(ctx.client_id)
  preview_cte(new_preview(client.config.cmd[1], client.root_dir), command.arguments[2])
end

-- Saving recompiles the model, which moves the CTE offsets. Until the
-- recompile has started the server still answers with the old lenses, and
-- after that with none until it is done, so wait for the start, then poll.
local waiting_for_compile = {}

local function preview_cte_under_cursor(bufnr)
  local client = vim.lsp.get_clients({ bufnr = bufnr, name = 'dbt' })[1]
  if not client then return vim.notify('dbt: language server not running', vim.log.levels.WARN) end
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  -- After a save the tab opens right away, while waiting for the compile
  local preview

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
      if not cte then
        if preview then set_result(preview, { 'dbt: no CTE at cursor' }) end
        return vim.notify('dbt: no CTE at cursor', vim.log.levels.WARN)
      end
      preview_cte(preview or new_preview(client.config.cmd[1], client.root_dir), cte.command.arguments[2])
    end, bufnr)
  end

  if vim.bo[bufnr].modified then
    local started = false
    local function start()
      if started then return end
      started = true
      request_lenses()
    end
    table.insert(waiting_for_compile, start)
    vim.cmd('silent write')
    preview = new_preview(client.config.cmd[1], client.root_dir)
    set_result(preview, { 'Waiting for dbt to compile...' })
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

-- Sets up a SQL buffer outside a dbt project
function M.attach_plain(bufnr)
  vim.keymap.set('n', '<leader>r', function() preview_statement_under_cursor(bufnr) end,
    { buffer = bufnr, desc = 'sql: preview query under cursor' })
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
