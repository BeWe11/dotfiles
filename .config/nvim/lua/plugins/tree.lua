require("nvim-tree").setup({
    sort_by = "case_sensitive",
    view = {
        adaptive_size = true,
    },
    renderer = {
        group_empty = true,
        indent_markers = {
            enable = true,
      },
    },
})

vim.keymap.set("n", "<leader>fn", ":NvimTreeToggle<CR>", { desc = "File tree" })
