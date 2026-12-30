# argc --argc-export の JSON を carapace の spec に直す。
# $statics: 出力が固定の関数の候補 {関数名: ["値\t説明", ...]}
def line: ((. // "") | split("\n")[0]) // "";
def bylabel:
  (. // "") | ascii_downcase
  | if test("dir$|directory|folder") then ["$directories"]
    elif test("path|file|^fname$|^arg$|^any$") then ["$files"]
    else [] end;
def action($label; $opt; $fn; $pos; $cmd):
  (if .choice == null then ($label | bylabel)
   elif .choice.type == "Values" then .choice.data
   else .choice.data[0] as $f
     | if $statics[$f] then $statics[$f]
       else ["$(bash ~/.config/carapace/argc/run.bash \([$cmd, $f, $opt, $fn] + $pos | join(" "))) ||| $nospace(=:/,)"] end
   end) as $a
  | if .delimiter and ($a | length > 0) then ["$uniquelist(\(.delimiter))"] + $a else $a end;
# [短い名前, 長い名前] は1つにまとめ、残りの別名は1つずつ別のフラグにする。
def key: ltrimstr("-") | ltrimstr("-");
# -x と --x は carapace では同じ名前になり片方しか出ないので、--x を残す (exiftool は -x が正式なので逆)。
def dedupe($cmd):
  (map(select(startswith("--") == ($cmd != "exiftool")) | {key: key, value: true}) | from_entries) as $win
  | map(select((startswith("--") == ($cmd != "exiftool")) or ($win[key] | not)));
def entries:
  map(select(test("^--?[A-Za-z0-9?#@][A-Za-z0-9_.-]*$"))) as $n
  | ($n | map(select(test("^-[^-]"))) | sort_by(length)) as $s
  | ($n | map(select(startswith("--")))) as $l
  | if ($s | length > 0) and ($l | length > 0)
    then [[$s[0], $l[0]]] + ($s[1:] + $l[1:] | map([.]))
    else $n | map([.]) end;
def conv($cmd; $root):
  (.command_fn // .name) as $fn
  | [.positionals[].id] as $pos
  | ([.flag_options[].names[]] | dedupe($cmd)) as $keep
  | (reduce (.flag_options[] | . as $o | (.names | map(select(IN($keep[]))) | entries)[] | {o: $o, n: .}) as $e
      ({seen: {}, out: []};
       .seen as $seen
       | ($e.n | map(select($seen[key] | not))) as $n
       | if $n == [] then . else
           .out += [{o: $e.o, n: $n}] | reduce $n[] as $x (.; .seen[$x | key] = true)
         end) | .out) as $flags
  | {name: (if $root then $cmd else .name end)}
  + (if (.aliases // []) == [] then {} else {aliases} end)
  + {description: (.describe | line)}
  + (if $cmd == "gcc" then {parsing: "disabled"}
     elif any(.positionals[]; .terminated) or ($cmd | IN("npx", "pnx")) then {parsing: "non-interspersed"}
     else {} end)
  + (if $flags == [] or $cmd == "gcc" then {} else
      {flags: ($flags | map(
        .o as $o
        | {key: ((.n | join(", "))
             # 候補があり、値を次の引数でも受け取れるものは "=" にする ("?" だと --flag=値 の形しか補完されない)。
             # 候補があり、値を次の引数でも受け取れるものは "=" にする ("?" だと --flag=値 の形しか補完されない)。
             + (if $o.flag then "" elif $o.num_args == [0, 1] and ($o.choice == null or $o.prefixed or $o.assigned) then "?" else "=" end)
             + (if $o.multiple_occurs then "*" else "" end)),
           value: (if $o.num_args[1] > 1
             then {description: ($o.describe | line), nargs: (if $o.num_args[1] > 100 then -1 else $o.num_args[1] end)}
             else ($o.describe | line) end)}) | from_entries)} end)
  + (($flags | map(select(.o.flag | not)
        | . as $f
        | {key: (.n[-1] | key),
           value: (.o | action(.notations[0]; .id; $fn; $pos; $cmd))}
        | select(.value != [])) | from_entries) as $cf
     | (if $cmd == "gcc" then {} else $cf end) as $cf
     | [.positionals[] | {m: .multiple, a: action(.notation; "-"; $fn; $pos; $cmd)}] as $p
     | ((if $cf == {} then {} else {flag: $cf} end)
        + (($p | map(select(.m | not) | .a)) as $x | if ($x | all(. == [])) and ($p | all(.m | not)) then {} elif $x == [] then {} else {positional: $x} end)
        + (($p | map(select(.m) | .a) | first // []) as $x | if $x == [] then {} else {positionalany: $x} end))
     | if . == {} then {} else {completion: .} end)
  + (if (.subcommands // []) == [] then {} else {commands: [.subcommands[] | conv($cmd; false)]} end);
conv($cmd; true)
