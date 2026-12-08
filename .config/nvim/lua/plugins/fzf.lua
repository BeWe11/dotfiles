-- Open fzf in a floating window inside Neovim. In tmux, fzf.vim defaults to a
-- tmux floating pane, where the tmux navigator bindings take C-j/C-k away
vim.g.fzf_layout = { window = { width = 0.9, height = 0.6 } }

-- Take the colors from the colorscheme
vim.g.fzf_colors = {
  fg = { "fg", "Normal" },
  bg = { "bg", "Normal" },
  hl = { "fg", "Comment" },
  ["fg+"] = { "fg", "CursorLine", "CursorColumn", "Normal" },
  ["bg+"] = { "bg", "CursorLine", "CursorColumn" },
  ["hl+"] = { "fg", "Statement" },
  info = { "fg", "PreProc" },
  border = { "fg", "Ignore" },
  prompt = { "fg", "Conditional" },
  pointer = { "fg", "Exception" },
  marker = { "fg", "Keyword" },
  spinner = { "fg", "Label" },
  header = { "fg", "Comment" },
}

-- Commands with a preview: hidden (toggle with ?) or, with !, fullscreen with
-- the preview on the right
vim.cmd([[
" Search file contents with ripgrep
command! -bang -nargs=* Find
  \ call fzf#vim#grep(
  \   'rg --column --line-number --no-heading --color=always --smart-case '.shellescape(<q-args>), 1,
  \   <bang>0 ? fzf#vim#with_preview({'options': '--delimiter : --nth 4.. --exact'}, 'right:50%')
  \           : fzf#vim#with_preview({'options': '--delimiter : --nth 4.. --exact'}, 'right:50%:hidden', '?'),
  \   <bang>0)

command! -bang -nargs=? -complete=dir Files
  \ call fzf#vim#files(
  \   <q-args>,
  \   <bang>0 ? fzf#vim#with_preview('right:50%')
  \           : fzf#vim#with_preview('right:50%:hidden', '?'),
  \   <bang>0)

command! -bang -nargs=? -complete=dir GFiles
  \ call fzf#vim#gitfiles(
  \   <q-args>,
  \   <bang>0 ? fzf#vim#with_preview('right:50%')
  \           : fzf#vim#with_preview('right:50%:hidden', '?'),
  \   <bang>0)

" More space for side-by-side diffs
command! -bar -bang -range=% Commits let b:fzf_winview = winsaveview() | <line1>,<line2>call fzf#vim#commits(fzf#vim#with_preview({ "placeholder": "", 'options': '--preview-window=right,70%' }), <bang>0)
command! -bar -bang -range=% BCommits let b:fzf_winview = winsaveview() | <line1>,<line2>call fzf#vim#buffer_commits(fzf#vim#with_preview({ "placeholder": "", 'options': '--preview-window=right,70%' }), <bang>0)
]])

local map = vim.keymap.set
map("n", "<leader>ff", ":Files<CR>")
map("n", "<leader>fF", ":Files!<CR>")
map("n", "<leader>fgf", ":GFiles<CR>")
map("n", "<leader>fgF", ":GFiles!<CR>")
map("n", "<leader>fbb", ":Buffers<CR>")
map("n", "<leader>fbB", ":Buffers!<CR>")
map("n", "<leader>fi", ":Find<CR>")
map("n", "<leader>fI", ":Find!<CR>")
map("n", "<leader>fc", ":Commits<CR>")
map("n", "<leader>fC", ":Commits!<CR>")
map("", "<leader>fl", ":BCommits<CR>")
map("", "<leader>fL", ":BCommits!<CR>")
-- Search for the selection
map("v", "<leader>fi", 'y :Find <C-R>"<CR>')
map("v", "<leader>fI", 'y :Find! <C-R>"<CR>')
