# argc-completions (f140bf8) の completions/ruby.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> STATIC
_static_disable() {
    cat <<-'ARGCEOF'
	gems	Rubygems (only for debugging, default: enabled)
	error_highlight	error_highlight (default: enabled)
	did_you_mean	did_you_mean (default: enabled)
	syntax_suggest	syntax_suggest (default: enabled)
	rubyopt	RUBYOPT environment variable (default: enabled)
	frozen-string-literal	Freeze all string literals (default: disabled)
	yjit	In-process JIT compiler (default: disabled)
	zjit	Method-based JIT compiler (default: disabled)
ARGCEOF
}

_static_dump() {
    cat <<-'ARGCEOF'
	insns	Instruction sequences
	yydebug	yydebug of yacc parser generator
	parsetree	Abstract syntax tree (AST)
	-optimize	Disable optimization (affects insns)
	+error-tolerant	Error-tolerant parsing (affects yydebug, parsetree)
	+comment	Add comments to AST (affects parsetree with --parser=parse.y)
ARGCEOF
}

_static_enable() {
    cat <<-'ARGCEOF'
	gems	Rubygems (only for debugging, default: enabled)
	error_highlight	error_highlight (default: enabled)
	did_you_mean	did_you_mean (default: enabled)
	syntax_suggest	syntax_suggest (default: enabled)
	rubyopt	RUBYOPT environment variable (default: enabled)
	frozen-string-literal	Freeze all string literals (default: disabled)
	yjit	In-process JIT compiler (default: disabled)
	zjit	Method-based JIT compiler (default: disabled)
ARGCEOF
}
# <<< STATIC
# >>> CHOICES
_choice_encoding() {
    ruby -e 'puts Encoding.name_list.sort'
}

_choice_require() {
    ruby -e 'puts Gem::Specification.map(&:name).uniq.sort' 2>/dev/null
}

_choice_warning() {
    printf '%s\n' 0 1 2 :deprecated :experimental :performance :strict_unused_block
}
# <<< CHOICES
