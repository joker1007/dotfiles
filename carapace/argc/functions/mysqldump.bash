# argc-completions (f140bf8) の completions/mysqldump.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_database() {
    _argc_util_cache 3600 _helper_database_names "mysqldump__databases:${argc_host:-}:${argc_port:-}:${argc_socket:-}:${argc_user:-}"
}

_choice_ignore_table() {
    _argc_util_mode_parts .
    case "$argc__parts_len" in
    1) _choice_database | _argc_util_transform suffix=. nospace ;;
    2) _choice_table ;;
    esac
}

_choice_table() {
    local db="${argc__parts_values[0]:-${argc_database:-}}"
    if [[ -z "$db" ]]; then
        return 0
    fi
    if [[ -z "${argc__parts_values[0]:-}" && -n "${argc_databases:-}" ]]; then
        _choice_database
        return 0
    fi
    _argc_util_cache 3600 _helper_table_names "mysqldump__tables:${db}:${argc_host:-}:${argc_port:-}:${argc_socket:-}:${argc_user:-}"
}

_helper_database_names() {
    _helper_mysql_query 'SELECT SCHEMA_NAME FROM information_schema.SCHEMATA LIMIT 200'
}

_helper_mysql_query() {
    command -v mysql >/dev/null 2>&1 || return 0
    local -a opts=(--batch --skip-column-names --connect-timeout=2 -e "$1")
    [[ -n "${argc_host:-}" ]] && opts+=(--host "$argc_host")
    [[ -n "${argc_port:-}" ]] && opts+=(--port "$argc_port")
    [[ -n "${argc_socket:-}" ]] && opts+=(--socket "$argc_socket")
    [[ -n "${argc_user:-}" ]] && opts+=(--user "$argc_user")
    mysql "${opts[@]}" 2>/dev/null || true
}

_helper_table_names() {
    local db="${argc__parts_values[0]:-${argc_database:-}}"
    _helper_mysql_query "SELECT TABLE_NAME FROM information_schema.TABLES WHERE TABLE_SCHEMA = '${db//\'/\'\'}' LIMIT 500"
}
# <<< CHOICES
