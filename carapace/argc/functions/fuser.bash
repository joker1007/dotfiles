# argc-completions (f140bf8) の completions/linux/fuser.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> STATIC
_static_namespace() {
    cat <<-'ARGCEOF'
	file	file names, the default
	udp	local UDP ports
	tcp	local TCP ports
ARGCEOF
}
# <<< STATIC
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_name() {
    _argc_util_comp_path
}

_choice_signal() {
    fuser -l 2>/dev/null | gawk '{
        for (i = 1; i <= NF; i++) print $i
    }'
}
# <<< CHOICES
