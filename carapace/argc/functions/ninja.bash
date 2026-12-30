# argc-completions (f140bf8) の completions/ninja.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_d() { _helper_ninja_list ninja -d list; }

_choice_t() { _helper_ninja_list ninja -t list; }

_choice_targets() {
    local dir="${argc_C:-}"
    if [[ -n "$dir" ]]; then
        ninja -C "$dir" -t targets all 2>/dev/null | gawk -F: '{ if ($1 != "") print $1 }'
    else
        ninja -t targets all 2>/dev/null | gawk -F: '{ if ($1 != "") print $1 }'
    fi
}

_choice_w() { _helper_ninja_list ninja -w list; }

_helper_ninja_list() {
    "$@" 2>/dev/null | gawk '
        /^[[:space:]]*[^[:space:]]+[[:space:]][[:space:]]+/ {
            line=$0
            sub(/^[[:space:]]+/, "", line)
            split(line, f, /[[:space:]]+/)
            val=f[1]
            desc=line
            sub(/^[^[:space:]]+[[:space:]]+/, "", desc)
            if (match(val, /^[^=]+=\{[^}]+\}$/)) {
                match(val, /^([^=]+)=\{([^}]+)\}$/, m)
                n=split(m[2], parts, ",")
                for (i=1; i<=n; i++) print m[1] "=" parts[i] "\t" desc
            } else if (val != "") {
                print val "\t" desc
            }
        }
    '
}
# <<< CHOICES
