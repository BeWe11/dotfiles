-- which-key: after a prefix (<leader>, g, z, [, ], ", ', ...) a popup lists
-- the keys that can follow, with the desc of each mapping. Also :WhichKey.
local wk = require("which-key")

wk.setup({
  delay = 1500, -- ms before the popup shows; keys typed within it never see it
})

-- Names of the <leader> groups
wk.add({
  { "<leader>a", group = "align" },
  { "<leader>b", group = "buffers" },
  { "<leader>c", group = "comment" },
  { "<leader>f", group = "find" },
  { "<leader>fb", group = "buffers" },
  { "<leader>fg", group = "git files" },
  { "<leader>g", group = "git" },
  { "<leader>h", group = "git hunks" },
  { "<leader>i", group = "inlay hints" },
  { "<leader>s", group = "windows" },
})
