#!/bin/sh

PWD=$(pwd)

set -x

ln -sf ${PWD}/gitconfig ~/.gitconfig
ln -sf ${PWD}/nvim ~/.config/nvim
ln -sf ${PWD}/tmux.conf ~/.tmux.conf
ln -sf ${PWD}/sheldon ~/.config/sheldon
ln -sf ${PWD}/zshrc ~/.zshrc
ln -sf ${PWD}/zsh ~/.zsh
ln -sf ${PWD}/zshenv ~/.zshenv
ln -sf ${PWD}/irbrc ~/.irbrc
ln -sf ${PWD}/gitconfig ~/.gitconfig
ln -sf ${PWD}/tigrc ~/.tigrc
mkdir -p ~/.config/peco
ln -sf ${PWD}/peco_config.json ~/.config/peco/config.json
mkdir -p ~/.tmux/plugins
ln -sf ${PWD}/tpm ~/.tmux/plugins/tpm
ln -sf ${PWD}/i3 ~/.config/i3
ln -sf ${PWD}/i3_sway ~/.config/i3_sway
ln -sf ${PWD}/zellij ~/.config/zellij
mkdir -p ~/.config/herdr
ln -sf ${PWD}/herdr/config.toml ~/.config/herdr/config.toml
mkdir -p ~/.config/opencode
ln -sf ${PWD}/opencode/opencode.json ~/.config/opencode/opencode.json
ln -sf ${PWD}/opencode/cli.json ~/.config/opencode/cli.json
for plugin in ${PWD}/herdr-plugins/*/; do
  herdr plugin link "${plugin%/}"
done
mkdir -p ~/.config/ponsh/local
ln -sf ${PWD}/ponsh/env.ponsh ~/.config/ponsh/env.ponsh
ln -sf ${PWD}/ponsh/config.ponsh ~/.config/ponsh/config.ponsh
ln -sfn ${PWD}/ponsh/conf.d ~/.config/ponsh/conf.d
mkdir -p ~/.config/ghostty
ln -sf ${PWD}/ghostty/config ~/.config/ghostty/config
