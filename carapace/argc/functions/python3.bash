# argc-completions (f140bf8) の completions/python3.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_module() {
    _argc_util_cache 3600 _choice_module_uncached
}

_choice_module_uncached() {
    command python -c 'import pkgutil; print("\n".join(sorted(m.name for m in pkgutil.iter_modules())))' 2>/dev/null
}

_choice_warning() {
    _argc_util_mode_parts :
    case "$argc__parts_len" in
        1)
            printf '%s\n' all always default error ignore module once
            ;;
        3)
            printf '%s\n' BytesWarning DeprecationWarning EncodingWarning \
                FutureWarning ImportWarning PendingDeprecationWarning \
                ResourceWarning RuntimeWarning SyntaxWarning UnicodeWarning \
                UserWarning Warning
            ;;
    esac
}

_choice_xoption() {
    cat <<-'EOF' | _argc_util_comp_kv =
	dev;;enable Python Development Mode
	faulthandler;;dump the Python traceback on fatal errors
	frozen_modules=on,off;;whether to use frozen modules
	importtime;;show how long each import takes
	int_max_str_digits=;;limit the size of int<->str conversions (0 disables the limit)
	no_debug_ranges;;don't include extra location information in code objects
	perf;;support the Linux perf profiler
	pycache_prefix=__argc_value=dir;;write .pyc files to a parallel tree
	showrefcount;;output the reference count and used memory blocks
	tracemalloc=;;trace Python memory allocations
	utf8=0,1;;enable or disable UTF-8 mode
	warn_default_encoding;;enable EncodingWarning for encoding=None
	EOF
}
# <<< CHOICES
