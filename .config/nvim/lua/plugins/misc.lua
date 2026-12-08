vim.cmd [[
" Activate python-syntax extra highlighting
let g:python_highlight_all = 1

" Split settings
set splitright
set fillchars+=vert:\ |
autocmd ColorScheme * highlight VertSplit cterm=NONE ctermfg=Green ctermbg=NONE

" Misc
highlight Comment gui=italic cterm=italic
set lazyredraw
au BufRead,BufNewFile,BufFilePre *.mmd set filetype=markdown
set showmatch
set number

set mouse=a


" Autosave
set autowrite

" set cursorline

" Tab settings
set expandtab
set tabstop=4
set shiftwidth=4
" set smarttab

set ttimeoutlen=0

" color column
set colorcolumn=80
set textwidth=79
set nowrap           " do not automatically wrap on load
set formatoptions-=t " do not automatically wrap text when typing

" key remaps
nnoremap <leader>bw :bp\|bd #<CR>
nnoremap <leader>ev :vsplit $MYVIMRC<CR>
nnoremap <leader>lv :source $MYVIMRC<CR>
nnoremap <silent> <S-l> :nohl<CR><C-l>
nmap <Leader>f10 <F10>
nmap cp :let @+ = expand("%:p")<CR>
]]
