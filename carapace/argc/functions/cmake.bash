# argc-completions (f140bf8) の completions/cmake.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_cmake_cache_entry() {
    local file="${argc_B:-.}/CMakeCache.txt"
    [[ -f "$file" ]] || return 0
    sed -n 's/^\([A-Za-z_][A-Za-z0-9_.-]*\):[A-Za-z][A-Za-z0-9_]*=.*/\1/p' "$file"
}

_choice_cmake_generator() {
    cmake --help 2>/dev/null | gawk '
        /^Generators$/ { in_generators = 1; next }
        in_generators && /^[[:space:]]*$/ && found { exit }
        in_generators && /=/ {
            line = $0
            sub(/^[*[:space:]]+/, "", line)
            sub(/[[:space:]]*=.*/, "", line)
            print line
            found = 1
        }'
}

_choice_cmake_help() {
    _choice_cmake_help_manual
    _choice_cmake_help_command
    _choice_cmake_help_diagnostic
    _choice_cmake_help_module
    _choice_cmake_help_policy
    _choice_cmake_help_property
    _choice_cmake_help_variable
}

_choice_cmake_help_command() {
    cmake --help-command-list 2>/dev/null
}

_choice_cmake_help_diagnostic() {
    cmake --help-diagnostic-list 2>/dev/null
}

_choice_cmake_help_manual() {
    cmake --help-manual-list 2>/dev/null | sed -e 's/([0-9][0-9]*)$//'
}

_choice_cmake_help_module() {
    cmake --help-module-list 2>/dev/null
}

_choice_cmake_help_policy() {
    cmake --help-policy-list 2>/dev/null
}

_choice_cmake_help_property() {
    cmake --help-property-list 2>/dev/null
}

_choice_cmake_help_variable() {
    cmake --help-variable-list 2>/dev/null
}

_choice_cmake_preset() {
    local dir file
    if [[ -n ${argc_presets_file:-} ]]; then
        jq -b -r '.configurePresets[]? | .name' "$argc_presets_file" 2>/dev/null
        return 0
    fi
    dir="${argc_S:-}"
    if [[ -z "$dir" ]]; then
        dir="$(_argc_util_path_search_parent -p CMakePresets.json)"
    fi
    [[ -n "$dir" ]] || dir="."
    for file in "$dir/CMakePresets.json" "$dir/CMakeUserPresets.json"; do
        [[ -f "$file" ]] || continue
        jq -b -r '.configurePresets[]? | .name' "$file" 2>/dev/null
    done
}
# <<< CHOICES
