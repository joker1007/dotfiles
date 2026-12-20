# Do nothing if op is not installed
(( ${+commands[op]} )) || return

if [[ ! -e "$ZSH_CACHE_DIR/completions/_op" ]]; then
  op completion zsh >| "$ZSH_CACHE_DIR/completions/_op" &|
fi


if [ -f ~/.config/op/plugins.sh ]; then
  source ~/.config/op/plugins.sh
fi

# Over SSH the desktop app's unlock prompt appears on the local display, so
# fall back to a manual signin scoped to this shell (`opin`).
if [[ -n $SSH_CONNECTION ]]; then
  export OP_BIOMETRIC_UNLOCK_ENABLED=false
  opin() { eval "$(op signin --account my)" }
fi
