# argc-completions (f140bf8) の completions/mysql.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_mysql_database() {
    _argc_util_cache 3600 _choice_mysql_database_names "mysql__databases:${argc_host:-}:${argc_port:-}:${argc_socket:-}:${argc_user:-}"
}

# List database names from the server via a read-only information_schema query.
_choice_mysql_database_names() {
    local -a opts=(-e 'SELECT SCHEMA_NAME FROM information_schema.SCHEMATA LIMIT 200' --batch --skip-column-names --connect-timeout=2)
    [[ -n "${argc_host:-}" ]] && opts+=(--host "$argc_host")
    [[ -n "${argc_port:-}" ]] && opts+=(--port "$argc_port")
    [[ -n "${argc_socket:-}" ]] && opts+=(--socket "$argc_socket")
    [[ -n "${argc_user:-}" ]] && opts+=(--user "$argc_user")
    mysql "${opts[@]}" 2>/dev/null || true
}
# <<< CHOICES
