-- blink.cmp: completion from language servers, paths and buffer words, and on
-- the command line. LSP snippets are expanded by Neovim's vim.snippet.
require("blink.cmp").setup({
  keymap = {
    preset = "none",
    -- Select in the menu, else jump between the fields of an expanded snippet
    ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
    -- Only accepts a selected item, otherwise a plain newline
    ["<CR>"] = { "accept", "fallback" },
    ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
    ["<C-e>"] = { "cancel", "fallback" },
  },

  completion = {
    -- Nothing selected until <Tab>, which inserts the item right away
    list = { selection = { preselect = false, auto_insert = true } },
    menu = {
      draw = {
        columns = { { "kind_icon" }, { "label", "label_description", gap = 1 }, { "kind" } },
      },
    },
    documentation = { auto_show = true, auto_show_delay_ms = 300 },
  },

  sources = {
    default = { "lsp", "path", "buffer" },
  },

  cmdline = {
    -- Show the menu while typing, not only on <Tab>
    completion = { menu = { auto_show = true } },
  },
})

-- Color the kind icons and names like the code they stand for. blink.cmp
-- leaves this to the colorscheme, which base16-vim doesn't do. Applied on every
-- colorscheme change (F6) too, the colorscheme would clear it otherwise.
local kind_links = {
  Function = { "Function", "Method", "Constructor" },
  Type = { "Class", "Interface", "Struct", "Enum", "TypeParameter" },
  Identifier = { "Variable", "Field", "Property", "Reference" },
  Constant = { "Constant", "EnumMember", "Value", "Unit" },
  Keyword = { "Keyword" },
  Operator = { "Operator" },
  Include = { "Module", "File", "Folder" },
  Special = { "Snippet", "Color", "Event" },
  Comment = { "Text" },
}
local function link_kinds()
  for group, kinds in pairs(kind_links) do
    for _, kind in ipairs(kinds) do
      vim.api.nvim_set_hl(0, "BlinkCmpKind" .. kind, { link = group })
    end
  end
end
link_kinds()
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("BlinkCmpKindColors", { clear = true }),
  callback = link_kinds,
})
