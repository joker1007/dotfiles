# argc-completions (f140bf8) の completions/exiftool.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> STATIC
_static_charset() {
    cat <<-'ARGCEOF'
	UTF8	UTF-8 characters (default)
	Latin	Windows Latin1 (West European)
	Latin2	Windows Latin2 (Central European)
	Cyrillic	Windows Cyrillic
	Greek	Windows Greek
	Turkish	Windows Turkish
	Hebrew	Windows Hebrew
	Arabic	Windows Arabic
	Baltic	Windows Baltic
	Vietnam	Windows Vietnamese
	Thai	Windows Thai
	DOSLatinUS	DOS Latin US
	DOSLatin1	DOS Latin1
	DOSCyrillic	DOS Cyrillic
	MacRoman	Macintosh Roman
	MacLatin2	Macintosh Latin2 (Central Europe)
	MacCyrillic	Macintosh Cyrillic
	MacGreek	Macintosh Greek
	MacTurkish	Macintosh Turkish
	MacRomanian	Macintosh Romanian
	MacIceland	Macintosh Icelandic
	MacCroatian	Macintosh Croatian
ARGCEOF
}
# <<< STATIC
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_ext() {
    exiftool -listf | gawk 'NR > 1 { for (i = 1; i <= NF; i++) print $i }'
}

_choice_lang() {
    exiftool -lang | sed -e '1d' -e 's/^  //' | _argc_util_transform format=' - '
}
# <<< CHOICES
