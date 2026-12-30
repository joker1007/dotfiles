# argc-completions (f140bf8) の completions/git-filter-repo.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> CHOICES
_choice_refs() {
    git rev-parse --git-dir >/dev/null 2>&1 || return 0
    git for-each-ref --count=500 --format='%(refname:strip=2)' refs/heads refs/tags refs/remotes 2>/dev/null
}
# <<< CHOICES
