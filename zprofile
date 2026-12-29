[ -s ~/.zshenv ] && source ~/.zshenv

if uwsm check may-start; then
  exec systemd-cat -t uwsm_start uwsm start hyprland.desktop
fi

# ssh で対話ログインしたときは ponsh に乗り換える。起動できなければ zsh のまま続ける。
# ssh の中で開いた zsh -l はそのまま使えるように、最初のシェル (SHLVL が 1) だけを対象にする。
# zsh に入りたいとき: ssh -t ホスト zsh
if [[ -o interactive && -n $SSH_CONNECTION && -t 0 && $SHLVL -eq 1 && -z $NO_PONSH ]] &&
  ~/.local/bin/ponsh --norc -c true 2> /dev/null; then
  export SHELL=~/.local/bin/ponsh
  exec ~/.local/bin/ponsh
fi

# vim: ft=sh
