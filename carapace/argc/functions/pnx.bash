# argc-completions (f140bf8) の completions/pnx.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> STATIC
_static_reporter() {
    cat <<-'ARGCEOF'
	default	Rich visual output: a progress line, a packages diff, lifecycle output, and a Done in ... summary
	append-only	Like default but forces the append-only rendering even on a TTY — one line per update, no cursor movement
	ndjson	Newline-delimited JSON on stderr
	silent	No progress output
ARGCEOF
}
# <<< STATIC
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_exec() {
    _helper_local_package_bins
    _helper_cached_package_bins
}

_choice_exec_args() {
    if [[ "${#argc__positionals[@]}" -lt 2 ]]; then
        _choice_exec
        return 0
    fi
    local package="${argc__positionals[0]}"
    case "$package" in
        @*/*@*) package="${package%@*}" ;;
        @*) ;;
        *@*) package="${package%@*}" ;;
    esac
    argc__positionals[0]="$package"
    _argc_util_comp_subcommand 0
}

_choice_workspace() {
    pnpm recursive list --json 2>/dev/null | jq -b -r '.[] | .name // empty' 2>/dev/null
}

_helper_cached_package_bins() {
    local base dir
    for base in "${XDG_CACHE_HOME:-${HOME:-}/.cache}/pnpm/dlx" "${HOME:-}/Library/Caches/pnpm/dlx" "${LOCALAPPDATA:-}/pnpm-cache/dlx"; do
        base="${base//\\//}"
        for dir in "$base"/*/pkg/node_modules/.bin; do
            [[ -d "$dir" ]] || continue
            _helper_list_bins "$dir"
        done
    done | gawk '!seen[$0]++' | head -n 200
}

_helper_list_bins() {
    local dir="$1" bin name
    for bin in "$dir"/*; do
        [[ -e "$bin" ]] || continue
        name="${bin##*/}"
        case "$name" in
            *.cmd|*.ps1) continue ;;
        esac
        printf '%s\n' "$name"
    done
}

_helper_local_package_bins() {
    local pkg dir
    pkg="$(_argc_util_path_search_parent package.json)" || return 0
    [[ -n "$pkg" ]] || return 0
    dir="${pkg%/package.json}/node_modules/.bin"
    [[ -d "$dir" ]] || return 0
    _helper_list_bins "$dir"
}
# <<< CHOICES
