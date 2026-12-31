#!/usr/bin/env bash
# pueue の動的な候補。
# usage: pueue.bash tasks [state...]  タスク ID (state: Queued Stashed Running Paused Done Failed)
#        pueue.bash groups | envs | command
mode="$1"; shift
opts=()
[[ -n "$C_FLAG_CONFIG" ]] && opts+=(-c "$C_FLAG_CONFIG")
[[ -n "$C_FLAG_PROFILE" ]] && opts+=(-p "$C_FLAG_PROFILE")
args=()
for ((i = 0; ; i++)); do
    v="C_ARG$i"
    [[ -n "${!v+x}" ]] || break
    args+=("${!v}")
done
status() { pueue "${opts[@]}" status --json 2>/dev/null; }

case "$mode" in
tasks)
    # 指定済みの ID は出さない。
    status | jq -r --arg states "$*" --arg used "${args[*]}" '
        ($states | split(" ")) as $s | ($used | split(" ")) as $u
        | .tasks[]
        | (.status | if type == "object" then keys[0] else . end) as $st
        | (if $st == "Done" then (.status.Done.result | if type == "object" then keys[0] else . end) else $st end) as $r
        | (if $st == "Done" and $r != "Success" then "Failed" else $st end) as $k
        | select($s == [] or ($s | index($st)) or ($s | index($k)))
        | (.id | tostring) as $id | select($u | index($id) | not)
        | "\($id)\t[\($r)] \(if .group != "default" then "(\(.group)) " else "" end)\(if .label then "\(.label): " else "" end)\(.command | gsub("\\s+"; " ") | .[0:80])"'
    ;;
groups)
    status | jq -r '.groups | to_entries[] | "\(.key)\t\(.value.status), parallel: \(.value.parallel_tasks)"'
    ;;
envs)
    status | jq -r --arg id "${args[0]}" '.tasks[$id].envs // {} | keys[]'
    ;;
command)
    # 実行するコマンドとその引数は carapace に任せる。無ければファイル名。
    word="$C_VALUE"
    unset "${!C_@}"
    if [[ ${#args[@]} -eq 0 ]]; then
        compgen -c -- "$word" | grep '[[:alnum:]]' | sort -u
        [[ "$word" == */* ]] && compgen -f -- "$word"
        exit 0
    fi
    out="$(carapace "${args[0]}" export "${args[@]}" "$word" 2>/dev/null |
        jq -r '.values[]? | "\(.value)\t\(.description // "")"' 2>/dev/null)"
    if [[ -n "$out" ]]; then
        printf '%s\n' "$out"
    else
        compgen -f -- "$word" | while IFS= read -r f; do [[ -d "$f" ]] && f+=/; printf '%s\n' "$f"; done
    fi
    ;;
esac
