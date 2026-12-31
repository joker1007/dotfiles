#!/usr/bin/env bash
# flaggie の引数の補完。候補を "値<TAB>説明" で出す。
# 引数は [package ...] op [op ...] の繰り返しで、op は + - % で始まる。
word="$C_VALUE"
repo=/var/db/repos/gentoo

# 今の op の対象になるパッケージと、値を取るオプションの直後かどうかを調べる。
packages=() in_ops="" prev=""
for ((i = 0; ; i++)); do
    v="C_ARG$i"
    [[ -n "${!v+x}" ]] || break
    arg="${!v}"
    case "$prev" in --config-root | --diff) prev="$arg"; continue ;; esac
    prev="$arg"
    case "$arg" in
    --*) ;;
    [+%-]*) in_ops=1 ;;
    *)
        [[ -n "$in_ops" ]] && packages=() in_ops=""
        packages+=("$arg")
        ;;
    esac
done
case "$prev" in
--config-root) compgen -d -S / -- "$word"; exit ;;
--diff) exit ;;
esac

if [[ "$word" != [+%-]* ]]; then
    if [[ "$word" == */* ]]; then
        eix --only-names -A "${word%%/*}" 2>/dev/null | grep -F -- "${word%%/*}/"
    else
        printf '*/*\tすべてのパッケージ\n'
        sed 's|$|/\tcategory|' "$repo/profiles/categories"
        # 何も入力していないときは、多すぎるのでインストール済みだけにする。
        if [[ -z "$word" ]]; then args=(-I); else args=(-s "$word"); fi
        eix --only-names "${args[@]}" 2>/dev/null | awk -F/ '{print $2 "\t" $1}'
    fi
    exit
fi

op="${word:0:1}" rest="${word:1}" ns=""
[[ "$rest" == *::* ]] && ns="${rest%%::*}"

use_flags() {
    {
        cat "$repo/profiles/use.desc"
        for p in "${packages[@]}"; do
            [[ "$p" == */* ]] || p="[^:/]*/$p"
            grep -E "^${p//+/\\+}:" "$repo/profiles/use.local.desc" | sed 's/^[^:]*://'
        done
        for f in "$repo"/profiles/desc/*.desc; do
            n="${f##*/}"
            sed -n "s/^\([^# ][^ ]* - \)/${n%.desc}_\1/p" "$f"
        done
    } | awk -v ns="$ns" -v flags="$(
        for p in "${packages[@]}"; do
            [[ "$p" == *'*'* ]] || eix -e --pure-packages --format '<colliuse>\n' "$p" 2>/dev/null
        done
    )" '
        { i = index($0, " - "); if (i) desc[substr($0, 1, i - 1)] = substr($0, i + 3) }
        END {
            n = split(flags, f, /[ \n]+/)
            for (i = 1; i <= n; i++) { sub(/^[+-]/, "", f[i]); if (f[i] != "") want[f[i]] = 1 }
            # 対象のパッケージが決まらないときは、説明のあるフラグをすべて出す。
            empty = 1; for (k in want) empty = 0
            if (empty) for (k in desc) want[k] = 1
            for (k in want) {
                if (ns != "" && ns != "use" && ns != "auto") {
                    if (index(k, ns "_") != 1) continue
                    print substr(k, length(ns) + 2) "\t" desc[k]
                } else print k "\t" desc[k]
            }
        }'
}
keywords() {
    arch="$(uname -m)"; arch="${arch/x86_64/amd64}"; arch="${arch/aarch64/arm64}"
    printf '%s\t%s\n' "~$arch" testing "$arch" stable '**' 'any keyword' '~*' 'testing on any arch' '*' 'stable on any arch'
}
licenses() {
    sed -n 's/^\([A-Z][A-Z-]*\) .*/@\1\tlicense group/p' "$repo/profiles/license_groups"
    ls "$repo/licenses"
}

case "$ns" in
"")
    { use_flags; keywords; }
    printf '%s::\tnamespace\n' auto env kw lic prop restrict use
    for f in "$repo"/profiles/desc/*.desc; do n="${f##*/}"; printf '%s::\tUSE_EXPAND\n' "${n%.desc}"; done
    ;;
auto) use_flags; keywords ;;
env) ls /etc/portage/env ;;
kw) keywords ;;
lic) licenses ;;
prop) printf '%s\n' interactive live test_network test_privileged test_userns ;;
restrict) printf '%s\n' binchecks bindist fetch installsources mirror network-sandbox primaryuri splitdebug strip test userpriv ;;
*) use_flags ;;
esac 2>/dev/null | sed "s|^|$op${ns:+$ns::}|"

[[ "$op" == - ]] && printf '%s\t%s\n' \
    --config-root 'root directory of the configuration files' --debug 'enable debug output' \
    --diff 'program used to diff configs' --force 'act even if arguments are invalid' \
    --help 'print help text and exit' --no-diff 'do not diff configs' \
    --no-package-manager 'disable package manager interaction' \
    --pretend 'do not write any changes' --version 'print program version and exit'
exit 0
