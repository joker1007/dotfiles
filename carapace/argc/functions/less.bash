# argc-completions (f140bf8) の completions/less.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> CHOICES
_choice_search_options() {
    command cat <<-'EOF'
	E	Search multiple files
	F	Start search at first line of the first file
	K	Highlight matches but keep current position
	N	Search for lines which do NOT match
	R	Do a simple textual comparison
	W	Wrap around the current file
	-	Disable all default search modifiers
	EOF
}
# <<< CHOICES
