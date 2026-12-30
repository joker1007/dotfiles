# argc-completions (f140bf8) の completions/socat.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> CHOICES
if [[ -n "${ARGC_COMPLETIONS_ROOT:-}" && -f "${ARGC_COMPLETIONS_ROOT}/utils/_argc_utils.sh" ]]; then
    . "${ARGC_COMPLETIONS_ROOT}/utils/_argc_utils.sh"
fi

_choice_socat_address() {
    _argc_util_mode_parts ,
    if [[ "$argc__parts_len" -eq 1 ]]; then
        socat -hh 2>/dev/null | gawk '
            /^      [A-Z]/ {
                name = $1
                if (name ~ /\[/) { sub(/\[.*/, "", name); print name ":" }
                else if (name ~ /:/) { sub(/:.*/, "", name); print name ":" }
                else print name
            }
        ' | _argc_util_comp_parts : "$argc__parts_filter" "$argc__parts_prefix"
        return 0
    fi
    if [[ "$argc__parts_filter" == *=* ]]; then
        return 0
    fi
    socat -hh 2>/dev/null | gawk '/^      [a-z][a-z0-9-]*\t/ { print $1 "\000" }'
}
# <<< CHOICES
