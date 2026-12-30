#!/usr/bin/env bash
# argc-completions の定義を carapace の spec (../specs) と補完関数 (functions/) に変換する。
# argc は変換するときだけ必要で、補完の実行時には使わない。
#
# usage: ARGC=/path/to/argc ./generate.sh <argc-completions の checkout> [command...]
#        command を省略すると、今 ../specs にある argc 由来のものをすべて作り直す。
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$1"; shift
argc="${ARGC:-argc}"
rev="$(git -C "$repo" rev-parse --short HEAD)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
if [[ $# -eq 0 ]]; then
    mapfile -t cmds < <(grep -l '^# argc-completions ' "$here"/../specs/*.yaml | xargs -n1 basename -s .yaml)
    set -- "${cmds[@]}"
fi
cp "$repo/utils/_argc_utils.sh" "$here/utils.bash"
cp "$repo/LICENSE" "$here/LICENSE"

for cmd in "$@"; do
    src="$repo/completions/linux/$cmd.sh"
    [[ -f "$src" ]] || src="$repo/completions/$cmd.sh"
    funcs="$tmp/$cmd.bash"
    {
        echo "# argc-completions ($rev) の ${src#"$repo/"} から generate.sh で生成。MIT License (../LICENSE)"
        sed -n -e '/^# >>> STATIC/,/^# <<< STATIC/p' -e '/^# >>> CHOICES/,/^# <<< CHOICES/p' "$src"
    } > "$funcs"
    # 出力が固定の関数は候補を spec に直接書き、実行時に bash を起動しないで済ませる。
    ARGC_COMPLETIONS_ROOT='' bash -c '
        . "$1"
        for f in $(compgen -A function | grep -E "^_(static|choice)_"); do
            body="$(declare -f "$f")"
            [[ "$f" == _static_* || ( "$body" != *[\$\`\|\&]* && "$body" =~ ^[^{]*\{[[:space:]]*(printf\ \'\''%s\\n|cat\ \<\<) ) ]] || continue
            "$f" | tr -d "\0" | jq -Rn --arg f "$f" "{(\$f): [inputs | select(. != \"\")]}"
        done' _ "$funcs" | jq -s 'add // {}' > "$tmp/statics.json"
    "$argc" --argc-export "$src" |
        jq --arg cmd "$cmd" --argjson statics "$(cat "$tmp/statics.json")" -f "$here/spec.jq" > "$tmp/spec.json"
    {
        echo '# yaml-language-server: $schema=https://carapace.sh/schemas/command.json'
        echo "# argc-completions ($rev) から ../argc/generate.sh で生成。直接編集しない (MIT License: ../argc/LICENSE)"
        yq -p json -o yaml -P '.' "$tmp/spec.json"
    } > "$here/../specs/$cmd.yaml"
    if grep -q "argc/run.bash $cmd " "$here/../specs/$cmd.yaml"; then
        cp "$funcs" "$here/functions/$cmd.bash"
    else
        rm -f "$here/functions/$cmd.bash"
    fi
done
