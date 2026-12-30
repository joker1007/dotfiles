# argc-completions (f140bf8) の completions/duckdb.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> CHOICES
_choice_manual() {
    duckdb -no-init -no-agent -csv -noheader -c 'SELECT function_name FROM duckdb_functions()'
}
# <<< CHOICES
