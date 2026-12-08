dir=~/dotfiles                     # dotfiles directory
olddir=~/dotfiles_old              # old dotfiles backup directory
files=".bash_aliases \
       .bash_profile \
       .bashrc \
       .config/bat \
       .config/efm-langserver \
       .config/nvim \
       .config/workmux \
       .gitconfig \
       .tmux.conf \
       .zprofile \
       .zsh_aliases \
       .zshrc"                       # list of files/folders to symlink in homedir

# move any existing dotfiles in homedir to dotfiles_old directory, then create symlinks
for file in $files; do
    if [[ -e ~/$file && ! -h ~/$file ]]
    then
        if [ ! -d $olddir ]
        then
        echo "Creating $olddir to backup existing dotfiles in the home folder..."
        mkdir -p $olddir
        echo "...done!"
        fi
        echo "Moving ~/$file to $olddir/$file..."
        if [ -d $file ]
        then
            mv ~/$file/ $olddir
        else
            mv ~/$file $olddir
        fi
    echo "...done!"
    fi
    if [ -h ~/$file ]
    then
        echo "Symlink from ~/$file to $dir/$file already exists!"
    else
        echo "Creating symlink from ~/$file to $dir/$file..."
        mkdir -p `dirname $dir/$file`
        ln -s $dir/$file ~/$file
        echo "...done!"
    fi
done

# Python host for Neovim (UltiSnips needs it), see python3_host_prog in init.lua
if command -v uv >/dev/null 2>&1
then
    echo "Creating Neovim python host in $dir/.venv..."
    uv venv --allow-existing $dir/.venv
    uv pip install --python $dir/.venv/bin/python pynvim
    echo "...done!"
else
    echo "uv not found, skipping the Neovim python host (brew install uv, then rerun)"
fi

source ~/.zprofile
