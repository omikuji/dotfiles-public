#!/usr/bin/env bash
# 設定ファイルをホームディレクトリにシンボリックリンクで配置する。
# 既存のファイルは上書きされる(-f)ので、必要なら先に退避しておくこと。
set -eu

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

link() {
  mkdir -p "$(dirname "$2")"
  ln -fnsv "$DOTFILES/$1" "$2"
}

# zsh
link zsh/.zshrc   "$HOME/.zshrc"
link zsh/.zshenv  "$HOME/.zshenv"
link .inputrc     "$HOME/.inputrc"

# tmux
link tmux/.tmux.conf "$HOME/.tmux.conf"

# Neovim(プラグイン管理は Vundle)
link nvim/init.vim "$HOME/.config/nvim/init.vim"
if [ ! -d "$HOME/.config/nvim/bundle/Vundle.vim" ]; then
  git clone https://github.com/VundleVim/Vundle.vim.git "$HOME/.config/nvim/bundle/Vundle.vim"
fi

# vim / IdeaVim
link vim/.vimrc     "$HOME/.vimrc"
link vim/.ideavimrc "$HOME/.ideavimrc"

# Alacritty
link alacritty/alacritty.toml "$HOME/.config/alacritty/alacritty.toml"
link alacritty/theme.toml     "$HOME/.config/alacritty/theme.toml"

echo
echo "完了。Neovim を開いて :PluginInstall を実行するとプラグインが入ります。"
