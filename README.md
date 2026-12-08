# Setup

## Dotfiles

- Clone this repo into your homefolder and `cd` into it
- Run `./install.sh` to create symlinks from the dotfiles in this repo to your home directory, backups of your old dotfiles will be placed into `~/dotfiles_old`

## Terminal

- Download [iTerm2](https://iterm2.com/), then
  - Download [JetBrains Mono Nerd Font](https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip) (v3 or later, the Neovim icons use v3 codepoints) and install all of its fonts
  - Configure iTerm2 to use the `com.googlecode.iterm2.plist` file as its settings file

- Download and install [Homebrew](https://brew.sh/), then install the following brew packages:
  - fzf
  - git-delta
  - bat
  - htop
  - neovim
  - nvm
  - ripgrep
  - tmux
  - tmuxinator
  - tree-sitter-cli
  - wget
  - workmux
  - xz
  - uv

- Add the `tmux-256color` terminfo to the system ncurses, otherwise colors will be off when using system programs like `ls` while using tmux:
```bash
curl -O https://gist.githubusercontent.com/nicm/ea9cf3c93f22e0246ec858122d9abea1/raw/37ae29fc86e88b48dbc8a674478ad3e7a009f357/tmux-256color
/usr/bin/tic -x tmux-256color
rm tmux-256color
```
- Run `bat cache --build`, this will override the default `base16` theme with a custom one in `.config/bat/themes`. This seem only changes the line highlight color to a darker version to prevent comments from being unreadable when they are highlighted.

## Python

- Run `brew install ruff` to have ruff for formatting and linting (also its language server in Neovim) without activating an environment.

## Node

- Install the latest node.js LTS release using `nvm install --lts`

## Vim

- Plugins are installed by `vim.pack` on the first start, at the versions in `.config/nvim/nvim-pack-lock.json`. Update them with `:PackUpdate`.

- Tree-sitter parsers are compiled on the first start by nvim-treesitter, this needs `tree-sitter-cli` from Homebrew (not npm) and a C compiler (Xcode Command Line Tools). Run `:TSUpdate` after updating nvim-treesitter.

- Install Language Servers:
  - JavaScript/TypeScript: `brew install typescript` (TypeScript 7 or newer has the language server built in: `tsc --lsp`; a project's own `tsc` is preferred when it is 7 or newer)
  - Python (basedpyright for types, ruff for linting): `brew install basedpyright ruff`
  - HTML, Django templates and JSON: `brew install vscode-langservers-extracted`
  - YAML: `brew install yaml-language-server`. JSON and YAML files are checked against the schemas in [SchemaStore](https://www.schemastore.org) (package.json, GitHub Actions, dbt project and model files, ...), which the servers download when a file needs one
  - Lua (set up for Neovim's API and the installed plugins): `brew install lua-language-server`
  - dbt (language server and CTE previews, from dbt Fusion): `brew install dbt`

## MacOS

- In `Keyboard` setttings, increase `Key Repeat` to max and `Delay Until Repeat` to one before `short`
- Replace `Capslock` with `Escape`
- Install
  - [Docker](https://docs.docker.com/docker-for-mac/install/)
  - [Hidden](https://github.com/dwarvesf/hidden) to hide menu bar items
  - [Karabiner Elements](https://karabiner-elements.pqrs.org/) for keyboard customization
  - [Postgres](https://www.postgresql.org/download/macosx/) for macOS
  - [Obsidian](https://obsidian.md/) for markdown editing and note taking
  - [Scroll Reverser](https://pilotmoon.com/scrollreverser/) if using an external mouse
  - [SensibleSideButtons](https://sensible-side-buttons.archagon.net/) if using an external mouse (add this to login items for autostart)
  - [Magnet](https://apps.apple.com/us/app/magnet/id441258766) or [Rectangle](https://rectangleapp.com/) for window tiling
  - [Alfred](https://www.alfredapp.com/) or [Raycast](https://www.raycast.com/) as a spotlight replacement
  - [TablePlus](https://tableplus.com/) as a database viewer
  - [LICEcap](https://www.cockos.com/licecap/) to record screen sessions as GIFs
