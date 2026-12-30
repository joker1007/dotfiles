# argc-completions (f140bf8) の completions/difft.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> STATIC
_static_display() {
    cat <<-'ARGCEOF'
	side-by-side	Display the before file and the after file in two separate columns, with line numbers aligned according to unchanged content
	side-by-side-show-both	The same as side-by-side, but always uses two columns
	inline	A single column display, closer to traditional diff display
	json	Output the results as a machine-readable JSON array with an element per file
ARGCEOF
}
# <<< STATIC
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_override() {
    _argc_util_mode_kv :
    [[ -n "$argc__kv_key" ]] || return 0
    difft --list-languages 2>/dev/null | awk '!/^[[:space:]]/'
}
# <<< CHOICES
