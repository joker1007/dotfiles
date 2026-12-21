# Save the location of the current completion dump file.
if [[ -z "$ZSH_COMPDUMP" ]]; then
  ZSH_COMPDUMP="${ZDOTDIR:-$HOME}/.zcompdump-${ZSH_VERSION}"
fi

autoload -U compinit zrecompile
compinit -i -d "$ZSH_COMPDUMP"

# export CARAPACE_BRIDGES='fish'
# export CARAPACE_EXCLUDES='sudo,eza,mv'
# source <(carapace _carapace)
source <(carapace git zsh)
source <(carapace aws zsh)
source <(carapace bun zsh)
source <(carapace ollama zsh)

setopt auto_param_slash
setopt no_auto_remove_slash
unsetopt menu_complete   # do not autoselect the first completion entry
unsetopt flowcontrol
setopt auto_menu         # show completion menu on successive tab press
setopt complete_in_word
setopt always_to_end
setopt mark_dirs         # append / to completed directories
setopt magic_equal_subst # allow = to substitute the current word in completion

bindkey -M menuselect '^o' accept-and-infer-next-history
zstyle ':completion:*:*:*:*:*' menu select

zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'

zstyle ':completion:*:git:*' group-order 'main commands' 'alias commands' 'external commands'

# Complete . and .. special directories
zstyle ':completion:*' special-dirs true

zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'
[[ -z "$LS_COLORS" ]] || zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# disable named-directories autocompletion
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories

# Use caching so that commands like apt and dpkg complete are usable
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path $ZSH_CACHE_DIR

zstyle ':completion:*' completer _oldlist _complete _match _ignored _prefix

# fzf-tab
zstyle ':fzf-tab:*' query-string ''

autoload -U +X bashcompinit && bashcompinit

# zcompile the completion dump file if the .zwc is older or missing.
if command mkdir "${ZSH_COMPDUMP}.lock" 2>/dev/null; then
  zrecompile -q -p "$ZSH_COMPDUMP"
  command rm -rf "$ZSH_COMPDUMP.zwc.old" "${ZSH_COMPDUMP}.lock"
fi
