# Over SSH, ask for GPG passphrases on this terminal (see bin/pinentry-switch).
if [[ -n $SSH_CONNECTION ]]; then
  export GPG_TTY=$TTY
  export PINENTRY_USER_DATA=tty
fi
