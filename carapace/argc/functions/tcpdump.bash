# argc-completions (f140bf8) の completions/tcpdump.sh から generate.sh で生成。MIT License (../LICENSE)
# >>> STATIC
_static_time_stamp_precision() {
    cat <<-'ARGCEOF'
	micro	microsecond resolution
	nano	nanosecond resolution
ARGCEOF
}

_static_T() {
    cat <<-'ARGCEOF'
	aodv	Ad-hoc On-demand Distance Vector protocol
	carp	Common Address Redundancy Protocol
	cnfp	Cisco NetFlow protocol
	domain	Domain Name System
	lmp	Link Management Protocol
	pgm	Pragmatic General Multicast
	pgm_zmtp1	ZMTP/1.0 inside PGM/EPGM
	ptp	Precision Time Protocol
	radius	RADIUS
	resp	REdis Serialization Protocol
	rpc	Remote Procedure Call
	rtcp	Real-Time Applications control protocol
	rtp	Real-Time Applications protocol
	snmp	Simple Network Management Protocol
	someip	SOME/IP
	tftp	Trivial File Transfer Protocol
	vat	Visual Audio Tool
	vxlan	Virtual eXtensible Local Area Network
	wb	distributed White Board
	zmtp1	ZeroMQ Message Transport Protocol 1.0
ARGCEOF
}
# <<< STATIC
# >>> CHOICES
if [[ -n "$ARGC_COMPLETIONS_ROOT" && -f "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh" ]]; then
    . "$ARGC_COMPLETIONS_ROOT/utils/_argc_utils.sh"
fi

_choice_command() {
    if _argc_util_has_path_prefix; then
        _argc_util_comp_path
        return 0
    fi
    _argc_util_comp_command
}

_choice_exec() {
    if [[ -n "$argc__option" ]]; then
        local -n ref="$argc__option"
        argc__positionals=( "${ref[@]}" )
        unset -n ref
    fi
    if [[ "${#argc__positionals[@]}" -lt 2 ]]; then
        _choice_command
    else
        _argc_util_comp_subcommand 0
    fi
}

_choice_expression() {
    printf '%s\n' \
        ether link wlan ip ip6 arp tcp udp sctp iso isis rarp decnet fddi tr ppp slip \
        src dst ra ta addr1 addr2 addr3 addr4 \
        host net proto port portrange protochain gateway \
        less greater broadcast multicast inbound outbound \
        vlan mpls pppoed pppoes geneve vxlan \
        and or not
}

_choice_interface() {
    tcpdump -D 2>/dev/null | gawk '
        {
            sub(/^[0-9]+\./, "")
            sub(/ [\[(].*$/, "")
            print
        }'
}

_choice_linktype() {
    local -a iface=()
    if [[ -n "${argc_interface:-}" ]]; then
        iface=(-i "$argc_interface")
    fi
    tcpdump -L "${iface[@]}" 2>/dev/null | gawk '
        match($0, /^[[:space:]]*([^[:space:]]+) \(([^)]*)\)/, m) {
            print m[1] "\t" m[2]
        }'
}

_choice_time_stamp_type() {
    local -a iface=()
    if [[ -n "${argc_interface:-}" ]]; then
        iface=(-i "$argc_interface")
    fi
    tcpdump -J "${iface[@]}" 2>/dev/null | gawk '
        match($0, /^[[:space:]]+([^[:space:]]+) \(([^)]*)\)/, m) {
            print m[1] "\t" m[2]
        }'
}

_choice_user() {
    if command -v getent >/dev/null 2>&1; then
        getent passwd | gawk -F: 'NF >= 3 { print $1 "\t" $3 }'
    elif [[ -r /etc/passwd ]]; then
        gawk -F: 'NF >= 3 { print $1 "\t" $3 }' /etc/passwd
    fi
}
# <<< CHOICES
