-- lualine, laid out like vim-airline was. In tmux, tmuxline gives the tmux
-- status bar the same colors, updated whenever the colorscheme changes.

-- LSP part: diagnostic counts of the buffer with the symbols of the sign
-- column (lua/config/diagnostics.lua), a check mark when there are none. Only
-- shown when a language server is attached, a click lists the diagnostics.
local ok_icon = "\u{f00c}" -- nf-fa-check

local function lsp_status()
  if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then
    return ""
  end
  local signs = vim.diagnostic.config().signs.text
  local counts = vim.diagnostic.count(0)
  local parts = {}
  for severity = vim.diagnostic.severity.ERROR, vim.diagnostic.severity.HINT do
    if counts[severity] then
      table.insert(parts, signs[severity] .. " " .. counts[severity])
    end
  end
  return #parts > 0 and table.concat(parts, " ") or ok_icon
end

require("lualine").setup({
  options = {
    theme = "base16",
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch", "diff" },
    lualine_c = { "filename" },
    lualine_x = { "filetype" },
    lualine_y = {
      -- Encoding and line endings, only when they are not the usual UTF-8 and unix
      { "encoding", cond = function() return vim.bo.fileencoding ~= "" and vim.bo.fileencoding ~= "utf-8" end },
      { "fileformat", icons_enabled = false, cond = function() return vim.bo.fileformat ~= "unix" end },
      -- Same list as <leader>D
      { lsp_status, on_click = function() vim.diagnostic.setloclist() end },
    },
    lualine_z = { "progress", "location" },
  },
})

-- tmux status bar layout: tmuxline's powerline preset, with the agent status
-- of workmux after the window names (workmux's own format changes are
-- disabled in .config/workmux/config.yaml, they would keep the old colors)
local window = { "#I", "#W#{?@workmux_status, #{@workmux_status},}" }
vim.g.tmuxline_preset = {
  a = "#S",
  win = window,
  cwin = window,
  y = { "%Y-%m-%d", "%H:%M" },
  z = "#h",
  options = { ["status-justify"] = "left" },
  win_options = { ["window-status-activity-style"] = "none" },
}

-- tmux status bar colors from lualine's normal mode sections
local function tmux_colors()
  local function section(name)
    local hl = vim.api.nvim_get_hl(0, { name = "lualine_" .. name .. "_normal", link = false })
    if not hl.fg or not hl.bg then return nil end
    return { string.format("#%06x", hl.fg), string.format("#%06x", hl.bg), hl.bold and "bold" or "none" }
  end
  local a, b, c = section("a"), section("b"), section("c")
  if not (a and b and c) then return end
  vim.fn["tmuxline#api#set_theme"]({
    a = a, b = b, c = c, x = c, y = b, z = a,
    bg = c, win = c, cwin = b,
    -- windows with activity get the mode color
    ["win.activity"] = { a[2], c[2], "none" },
  })
end

if vim.env.TMUX then
  vim.api.nvim_create_autocmd({ "VimEnter", "ColorScheme" }, {
    group = vim.api.nvim_create_augroup("TmuxlineColors", { clear = true }),
    -- After lualine has updated its highlights for the new colorscheme
    callback = function() vim.schedule(tmux_colors) end,
  })
end
