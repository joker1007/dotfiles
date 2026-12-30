#!/usr/bin/env bash
# carapace の spec から argc-completions の補完関数を呼ぶための互換ランナー。
# usage: run.bash <command> <function> <option-id|-> <subcommand-fn> [positional-id...]
#
# carapace がマクロに渡す C_VALUE / C_ARG<n> / C_FLAG_<NAME> を argc の変数に直し、
# 関数の出力 (__argc_* の指示を含む) を carapace が読む "値<TAB>説明" に直す。

here="${BASH_SOURCE[0]%/*}"
cmd="$1" fn="$2" option="$3" argc__cmd_fn="$4"
shift 4

ARGC_OS=linux
ARGC_CWORD="$C_VALUE"
ARGC_LAST_ARG="$C_VALUE"
# utils の _argc_util_cache はこの下に cache/ を作る。
ARGC_COMPLETIONS_ROOT="${XDG_CACHE_HOME:-$HOME/.cache}/carapace/argc"

for v in "${!C_FLAG_@}"; do
    id="${v#C_FLAG_}"
    declare "argc_$id=${!v}" "argc_${id,,}=${!v}"
done
argc__positionals=()
for ((i = 0; ; i++)); do
    v="C_ARG$i"
    [[ -n "${!v+x}" ]] || break
    argc__positionals+=("${!v}")
    [[ $# -gt 0 ]] && declare "argc_${1//-/_}=${!v}" && shift
done
argc__args=("$cmd" "${argc__positionals[@]}" "$C_VALUE")
argc__cmd_arg_index=0
if [[ "$option" == - ]]; then
    argc__positionals+=("$C_VALUE")
else
    argc__option="argc_$option"
    declare -a "$argc__option"
    declare -n _ref="$argc__option"
    _ref+=("$C_VALUE")
    unset -n _ref
fi
unset "${!C_@}"

. "$here/utils.bash"
. "$here/functions/$cmd.bash"

# 別コマンドの引数の補完は argc ではなく carapace に任せる。
_argc_util_comp_subcommand() {
    local args=("${@:2}" "${argc__positionals[@]:$1}") out
    [[ ${#args[@]} -gt 0 ]] || args=("")
    args[-1]="$ARGC_LAST_ARG"
    out="$(carapace "${args[0]}" export "${args[@]}" 2>/dev/null |
        jq -r '.values[]? | "\(.value)\t\(.description // "")"' 2>/dev/null)"
    if [[ -n "$out" ]]; then
        printf '%s\n' "$out"
    else
        _argc_util_comp_path
    fi
}

mapfile -t lines < <("$fn" 2>/dev/null </dev/null | tr -d '\0')

prefix="" filter="$ARGC_CWORD" suffix="" chdir="" paths=()
for line in "${lines[@]}"; do
    case "$line" in
    __argc_prefix=*) prefix="${line#*=}" ;;
    __argc_filter=*) filter="${line#*=}" ;;
    __argc_suffix=*) suffix="${line#*=}" ;;
    __argc_cd=*) chdir="${line#*=}" ;;
    __argc_value=*) paths+=("${line#*=}") ;;
    esac
done

for line in "${lines[@]}"; do
    [[ -z "$line" || "$line" == __argc_* ]] && continue
    printf '%s%s\n' "$prefix" "$line"
done

[[ ${#paths[@]} -gt 0 ]] || exit 0
[[ -z "$chdir" ]] || cd "$chdir" 2>/dev/null || exit 0
search="$filter"
[[ "$search" == '~/'* ]] && search="$HOME/${search:2}"
for spec in "${paths[@]}"; do
    exts=""
    [[ "$spec" == *:* ]] && exts=",${spec#*:}," && exts="${exts//,./,}"
    while IFS= read -r file; do
        name="$file"
        [[ "$filter" == '~/'* ]] && name="~/${file#"$HOME/"}"
        [[ "${file##*/}" == .* && "${filter##*/}" != .* ]] && continue
        if [[ -d "$file" ]]; then
            printf '%s%s/\n' "$prefix" "$name"
        elif [[ "$spec" != dir* && ( -z "$exts" || "$exts" == *",${file##*.},"* ) ]]; then
            printf '%s%s%s\n' "$prefix" "$name" "$suffix"
        fi
    done < <(compgen -f -- "$search")
done
