# argc-completions (f140bf8) の completions/clang.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_clang_enum() {
    case "${argc__option:-}" in
    argc_fmodule_header)
        printf '%s\n' user system
        ;;
    argc_fsanitize_memtag_mode)
        printf '%s\n' sync async
        ;;
    argc_fsycl_device_image_split)
        printf '%s\t%s\n' \
            kernel "One device image per kernel" \
            translation_unit "One device image per translation unit" \
            link_unit "One device image per linking unit"
        ;;
    argc_ftime_report)
        printf '%s\t%s\n' \
            per-pass "One report for each pass" \
            per-pass-run "One report for each pass invocation"
        ;;
    argc_fuse_cuid)
        printf '%s\t%s\n' \
            hash "Generate IDs by hashing the file path and command line options" \
            random "Generate IDs as random numbers" \
            none "Disable ID generation"
        ;;
    argc_msimd)
        printf '%s\n' none lsx lasx
        ;;
    argc_mtls_size)
        printf '%s\t%s\n' \
            12 "4KB" \
            24 "16MB (default)" \
            32 "4GB" \
            48 "256TB"
        ;;
    esac
}

_choice_cpu() {
    local target="${argc_target:-}"
    if [[ -n "$target" ]]; then
        clang --target="$target" -mcpu=help 2>&1
    else
        clang -mcpu=help 2>&1
    fi | gawk '
        /^Available CPUs for this target:/ { seen = 1; next }
        seen && /^[[:space:]]+[^[:space:]]/ {
            sub(/^[[:space:]]+/, "")
            print
        }
    '
}

_choice_mprintf_kind() {
    printf '%s\t%s\n' \
        hostcall "Printing happens during kernel execution via hostcalls" \
        buffered "Printing happens after all kernel threads exit via a printf buffer"
}

_choice_mrecip() {
    printf '%s\n' all default none
}

_choice_std() {
    local lang="${argc_x:-}"
    if [[ -z "$lang" ]]; then
        case "${argc_file:-}" in
        *.cc | *.cpp | *.cxx | *.c++ | *.hh | *.hpp | *.hxx | *.h++) lang=c++ ;;
        *.m) lang=objective-c ;;
        *.mm) lang=objective-c++ ;;
        *) lang=c ;;
        esac
    fi
    clang -std=help -c -x "$lang" /dev/null -o /dev/null 2>&1 | gawk -v q="'" '
        $0 ~ /^note: use / {
            line = $0
            sub(/^note: use /, "", line)
            idx = index(line, " for ")
            if (idx == 0) next
            values = substr(line, 1, idx - 1)
            desc = substr(line, idx + 5)
            gsub(q, "", desc)
            n = split(values, parts, /, or |, | or /)
            for (i = 1; i <= n; i++) {
                v = parts[i]
                gsub(/^[[:space:]]+|[[:space:]]+$/, "", v)
                gsub(q, "", v)
                if (v != "") print v "\t" desc
            }
        }
    '
}
# <<< CHOICES
