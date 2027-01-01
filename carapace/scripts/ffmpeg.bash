#!/usr/bin/env bash
# ffmpeg / ffprobe の候補。インストールされている ffmpeg 自身のヘルプと一覧から作る。
# usage: ffmpeg.bash <ffmpeg|ffprobe> [graph]
#        graph を付けると、続けて入力する値 (フィルタグラフ、-show_entries) だけを出す。
#        spec 側で graph の方にだけ $nospace を付けるために分けている。
tool="$1" mode="${2:-plain}"
cur="$C_VALUE"
words=()
for ((i = 0; ; i++)); do
    v="C_ARG$i"
    [[ -n "${!v+x}" ]] || break
    words+=("${!v}")
done
prev=""
[[ ${#words[@]} -gt 0 ]] && prev="${words[-1]}"

q() { "$tool" -hide_banner "$@" 2>/dev/null </dev/null; }

# 値を取るのにヘルプに <...> が出ないもの、値を取らないのに出るもの。
no_placeholder=" filter_threads filter_buffered_frames filter_complex_threads thread_queue_size shortest_buf_duration
 stats_enc_pre stats_enc_post stats_mux_pre stats_enc_pre_fmt stats_enc_post_fmt stats_mux_pre_fmt vstats_version
 fps_mode apply_cropping guess_layout_max print_format data_dump_format "
no_placeholder="${no_placeholder//$'\n'/ }"
no_value=" hide_banner xerror re "

# 名前<TAB>ストリーム指定の可否<TAB>値<TAB>説明
main_options() {
    local topic=()
    [[ "$tool" == ffmpeg ]] && topic=(long)
    q -h "${topic[@]}" | awk '
        /AVOptions:$/ { exit }
        /^--?[^ ]/ {
            name = $1; spec = sub(/\[:<.*/, "", name)
            rest = substr($0, length($1) + 1); arg = ""
            if (match(rest, /^ <.*>  /) || match(rest, /^ <[^>]*> /)) {
                arg = substr(rest, 2, RLENGTH - 2); sub(/ +$/, "", arg); rest = substr(rest, RLENGTH + 1)
            }
            sub(/^ +/, "", rest)
            print name "\t" spec "\t" arg "\t" rest
        }'
}

# カーソルがある入出力ファイル 1 つ分の引数と、これまでの入力ファイル。
inputs=() section=()
for ((i = 0; i < ${#words[@]}; i++)); do
    if [[ "${words[i]}" == -i && $((i + 1)) -lt ${#words[@]} ]]; then
        inputs+=("${words[i + 1]}"); section=(); ((i++))
    else
        section+=("${words[i]}")
    fi
done
# 最初の -i より前はデコード側、後ろはエンコード側とみなす。
side=encoder format_side=muxer
[[ "$tool" == ffprobe || ${#inputs[@]} -eq 0 ]] && side=decoder format_side=demuxer

# 選択済みのコーデック・フォーマットの固有オプションと、共通の AVOptions。
av_help() {
    local i
    for ((i = 0; i + 1 < ${#section[@]}; i++)); do
        case "${section[i]}" in
        -c | -c:* | -codec | -codec:* | -[vas]codec) [[ "${section[i + 1]}" == copy ]] || q -h "$side=${section[i + 1]}" ;;
        -f) q -h "$format_side=${section[i + 1]}" ;;
        esac
    done
    q -h full | awk '/^AV(Codec|Format)Context AVOptions:$/ { on = 1; n++; print; next } /AVOptions:$/ { on = 0; if (n == 2) exit } on'
}
av_options() {
    av_help | awk '/^  -[^ ]+ +</ {
        name = $1; if (seen[name]++) next
        desc = $0; sub(/^ *[^ ]+ +<[^>]*> +[^ ]+ */, "", desc); print name "\t" desc
    }'
}
# av_values <オプション名> [型の出力先なし]: 定数を持つオプションの候補
av_values() {
    awk -v opt="$1" '
        /^ +[^ ]+ +<[a-z0-9_ ]+> +[.A-Z]+/ {
            if (on) exit
            if ($1 == opt) { on = 1; if ($2 == "<boolean>") { print "true"; print "false" } }
            next
        }
        on && /^     / {
            name = $1; desc = $0
            if (!sub(/^ +[^ ]+ +(-?[0-9]+ +)?[.A-Z]+ */, "", desc)) next
            print name "\t" desc; next
        }
        on { exit }'
}

with_prefix() { awk -v p="$1" '{ print p $0 }'; }

files() {
    local file name
    while IFS= read -r file; do
        name="$file"
        [[ "$cur" == '~/'* ]] && name="~/${file#"$HOME/"}"
        [[ "${file##*/}" == .* && "${cur##*/}" != .* ]] && continue
        [[ -d "$file" ]] && name+=/
        printf '%s\n' "$name"
    done < <(compgen -f -- "${cur/#'~/'/$HOME/}")
}

# names_desc <一覧> [フラグの正規表現]: "フラグ 名前[,名前] 説明" 形式の一覧
names_desc() {
    q "$1" | awk -v re="${2:-.}" '
        /^ *-+ *$/ { data = 1; next }
        data && NF >= 2 {
            flags = substr($0, 1, 7)
            if ($1 !~ re) next
            desc = $0; sub(/^ *[^ ]+ +[^ ]+ */, "", desc)
            n = split($2, names, ",")
            for (i = 1; i <= n; i++) print names[i] "\t" desc
        }'
}

# フィルタグラフの途中まで: 直前の区切り (, ; ]) より後ろを補完する。
graph() {
    local re="$1" rest="${cur##*[,;\]]}" head name opt
    head="${cur%"$rest"}"
    [[ "$rest" == *"["* ]] && return
    if [[ "$rest" != *=* ]]; then
        q -filters | awk -v re="$re" '
            $3 ~ /->/ {
                split($3, io, "->")
                if (io[1] !~ re || io[2] !~ re) next
                desc = $0; sub(/^ *[^ ]+ +[^ ]+ +[^ ]+ */, "", desc); print $2 "\t" desc
            }' | with_prefix "$head"
        return
    fi
    name="${rest%%=*}" opt="${rest#*=}"
    opt="${opt##*:}"
    head="${cur%"$opt"}"
    if [[ "$opt" == *=* ]]; then
        q -h "filter=${name%%@*}" | av_values "${opt%%=*}" | with_prefix "$head${opt%%=*}="
    else
        q -h "filter=${name%%@*}" | awk '
            /^ +[^ ]+ +<[a-z0-9_ ]+> +[.A-Z]+/ && !seen[$1]++ {
                desc = $0; sub(/^ *[^ ]+ +<[^>]*> +[^ ]+ */, "", desc); print $1 "=\t" desc
            }' | with_prefix "$head"
    fi
}

show_entries() {
    local rest="${cur##*:}" field
    if [[ "$rest" != *=* ]]; then
        q -sections | awk '/^ *-+ *$/ { data = 1; next } data { n = split($2, a, "/"); print a[n] }' | with_prefix "${cur%"$rest"}"
        return
    fi
    field="${rest##*[=,]}"
    # 項目名の一覧は用意されていないので、生成した短い映像と音声を実際に調べて取り出す。
    q -v quiet -f lavfi -show_optional_fields always -show_entries "${rest%%=*}" -read_intervals '%+#1' \
        -of default=nw=1 'testsrc=d=0.1[out0];sine=d=0.1[out1]' |
        awk -F= '{ sub(/^(TAG|DISPOSITION):/, "", $1) } !seen[$1]++ { print $1 }' | with_prefix "${cur%"$field"}"
}

streams() {
    local i
    for i in "${!inputs[@]}"; do
        printf '%s\t%s\n' "$i" "${inputs[i]}" "$i:v" "video" "$i:a" "audio" "$i:s" "subtitle"
        [[ -f "${inputs[i]}" ]] || continue
        timeout 1 ffprobe -v quiet -show_entries stream=index,codec_name,codec_type:stream_tags=language -of json "${inputs[i]}" </dev/null |
            jq -r --arg i "$i" '.streams[]? | "\($i):\(.index)\t\(.codec_type) \(.codec_name // "") \(.tags.language // "")"'
    done
}

# 直前の引数が値を取るオプションなら、その名前とストリーム指定。
name="" spec=""
if [[ "$prev" == -?* ]]; then
    name="${prev#-}"; spec="${name#*:}"; [[ "$name" == *:* ]] || spec=""
    name="${name%%:*}"
fi
type=.
case "$spec" in [vV]*) type='^V' ;; a*) type='^A' ;; s*) type='^S' ;; d*) type='^D' ;; esac

if [[ "$mode" == graph ]]; then
    case "$name" in
    vf) graph '[VN|]' ;;
    af) graph '[AN|]' ;;
    filter) case "$type" in '^V') graph '[VN|]' ;; '^A') graph '[AN|]' ;; *) graph . ;; esac ;;
    filter_complex | lavfi) graph . ;;
    show_entries) [[ "$tool" == ffprobe ]] && show_entries ;;
    esac
    exit 0
fi

case "$name" in
vf | af | filter | filter_complex | lavfi | show_entries) exit 0 ;;
i | o) files; exit 0 ;;
vcodec) type='^V' ;;& acodec) type='^A' ;;& scodec) type='^S' ;;& dcodec) type='^D' ;;&
c | codec | [vasd]codec)
    [[ "$side" == encoder ]] && printf 'copy\tstream copy without re-encoding\n'
    names_desc "-${side}s" "$type"; exit 0 ;;
f) names_desc "-${format_side}s"; exit 0 ;;
sources) names_desc -devices D; exit 0 ;;
sinks) names_desc -devices E; exit 0 ;;
pix_fmt | hwaccel_output_format)
    re=.; [[ "$name" == pix_fmt ]] || re=H
    q -pix_fmts | awk -v re="$re" '/^-----/ { d = 1; next } d && $1 ~ re { print $2 "\t" $3 " components, " $4 " bpp" }'; exit 0 ;;
sample_fmt) q -sample_fmts | awk 'NR > 1 { print $1 "\t" $2 " bit" }'; exit 0 ;;
ch_layout | channel_layout) q -layouts | awk '/^Standard/ { d = 1; getline; next } d && NF { print $1 "\t" $2 }'; exit 0 ;;
hwaccel) printf '%s\n' none auto; q -hwaccels | awk 'NR > 1 && NF'; exit 0 ;;
bsf) q -bsfs | awk 'NR > 1 && NF'; exit 0 ;;
disposition) printf '0\tclear all\n'; q -dispositions; exit 0 ;;
v | loglevel) printf '%s\n' quiet panic fatal error warning info verbose debug trace; exit 0 ;;
fps_mode | vsync) printf '%s\n' auto cfr vfr passthrough; exit 0 ;;
apply_cropping) printf '%s\n' none all codec container; exit 0 ;;
discard) printf '%s\n' none default noref bidir nokey all; exit 0 ;;
target) printf '%s\n' {,pal-,ntsc-,film-}{vcd,svcd,dvd,dv,dv50}; exit 0 ;;
pass) printf '%s\n' 1 2 3; exit 0 ;;
map) streams; exit 0 ;;
map_metadata | map_chapters | isync)
    for i in "${!inputs[@]}"; do printf '%s\t%s\n' "$i" "${inputs[i]}"; done
    printf -- '-1\tdisable\n'; exit 0 ;;
select_streams) printf '%s\n' $'v\tvideo' $'a\taudio' $'s\tsubtitle' $'d\tdata' v:0 a:0 s:0; exit 0 ;;
output_format | print_format | of) printf '%s\n' default compact csv flat ini json xml; exit 0 ;;
print_graphs_format) printf '%s\n' default compact csv flat ini json xml mermaid mermaidhtml; exit 0 ;;
data_dump_format) printf '%s\n' xxd base64; exit 0 ;;
h | help | -help | \?)
    kind="${cur%%=*}"
    case "$cur" in
    encoder=* | decoder=* | muxer=* | demuxer=*) names_desc "-${kind}s" | with_prefix "$kind=" ;;
    filter=*) q -filters | awk '$3 ~ /->/ { print "filter=" $2 }' ;;
    bsf=* | protocol=*) q "-${kind}s" | awk 'NF == 1 && !/:$/ { print $1 }' | with_prefix "$kind=" ;;
    *) printf '%s\n' long full {encoder,decoder,muxer,demuxer,filter,bsf,protocol}= ;;
    esac
    exit 0 ;;
esac

if [[ -n "$name" ]]; then
    IFS=$'\t' read -r found arg < <(main_options | awk -F'\t' -v n="-$name" '$1 == n { print "1\t" $3; exit }')
    if [[ -n "$found" && "$name" != profile ]]; then
        if [[ "$no_value" != *" $name "* && ( -n "$arg" || "$no_placeholder" == *" $name "* ) ]]; then
            case "$arg:$name" in *file*:* | *url*:* | *:stats_???_p*) [[ "$name" == *_fmt ]] || files ;; esac
            exit 0
        fi
    else
        # x264 / x265 はヘルプに値の一覧を持たない。
        x26x=""
        [[ " ${section[*]} " == *" libx26"[45]* ]] && x26x=1
        case "$x26x$name" in
        1preset) printf '%s\n' ultrafast superfast veryfast faster fast medium slow slower veryslow placebo; exit 0 ;;
        1tune)
            printf '%s\n' grain psnr ssim fastdecode zerolatency animation
            [[ " ${section[*]} " == *" libx264"* ]] && printf '%s\n' film stillimage
            exit 0 ;;
        1profile)
            if [[ " ${section[*]} " == *" libx264"* ]]; then printf '%s\n' baseline main high high10 high422 high444
            else printf '%s\n' main main10 main12 main422-10 main444-8 main444-10 mainstillpicture; fi
            exit 0 ;;
        esac
        help="$(av_help)"
        if [[ -n "$found" ]] || awk -v o="-$name" '$1 == o && $2 ~ /^</ { f = 1; exit } END { exit !f }' <<< "$help"; then
            # flags 型は a+b のように続けられる。
            head="${cur%"${cur##*[+-]}"}"
            av_values "-$name" <<< "$help" | awk -v p="$head" -v c="$cur" '
                index($1, c) == 1 { print; next } p != "" { print p $0 }'
            exit 0
        fi
    fi
fi

if [[ "$cur" == -*:* ]]; then
    base="${cur%%:*}"
    printf '%s\t%s\n' "$base:v" video "$base:a" audio "$base:s" subtitle "$base:v:0" "first video stream" "$base:a:0" "first audio stream" "$base:s:0" "first subtitle stream"
    if [[ "$base" == -metadata || "$base" == -map_metadata ]]; then printf '%s\n' "$base:g" "$base:s:v:0" "$base:s:a:0" "$base:s:s:0"; fi
elif [[ "$cur" == -* ]]; then
    { main_options | awk -F'\t' '{ print $1 "\t" $4 }'; av_options; } | awk -F'\t' '!seen[$1]++'
else
    files
fi
