# argc-completions (f140bf8) の completions/gcc.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_delegate() {
    local word="$ARGC_CWORD"
    local compiler="${argc__args[0]}"
    local prev="" prefix="" line
    local -A seen=()

    if (( ${#argc__args[@]} > 1 )); then
        prev="${argc__args[-2]}"
        if [[ "$word" != -* ]]; then
            case "$prev" in
            -I | -L | -B | -F | --sysroot | -isystem | -iquote | -idirafter | -iwithprefix | -iwithprefixbefore)
                _argc_util_comp_path dir
                return 0
                ;;
            esac
        fi
    fi

    if [[ "$word" != -* ]]; then
        _argc_util_comp_path
        return 0
    fi

    if [[ "$word" == *=* ]]; then
        prefix="${word%%=*}="
        printf '__argc_prefix=%s\n' "$prefix"
        printf '__argc_filter=%s\n' "${word#*=}"
    fi

    while IFS= read -r line; do
        [[ -n "$line" ]] || continue
        line="${line#"$prefix"}"
        [[ -n "$line" ]] || continue
        [[ -n "${seen["$line"]:-}" ]] && continue
        seen["$line"]=1
        if [[ "$line" == *= || "$line" == *- ]]; then
            printf '%s\0\n' "$line"
        else
            printf '%s\n' "$line"
        fi
    done < <("$compiler" --completion="$word" 2>/dev/null)
    return 0
}
# <<< CHOICES
