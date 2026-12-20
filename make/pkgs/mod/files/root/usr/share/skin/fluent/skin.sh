# Fluent skin for Freetz-NG. This file is sourced by the CGI framework,
# not executed directly -- it has no shebang on purpose.
# Markup contract: see base.css (same theme, /usr/share/style/fluent/).

skin_head() {
	local title=$1 id=$2
	local hname
	hname="$(hostname -s | html)"
	if [ "$hname" != "fritz" ]; then
		hname="&nbsp;&#64;${hname}"
	else
		hname=""
	fi
	cat << EOF
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$(html "$title")&nbsp;&ndash; Freetz-NG${hname}</title>
<link rel="stylesheet" type="text/css" href="/style/fluent/base.css">
<link rel="stylesheet" type="text/css" href="/style/colorscheme.css">
EOF
	_cgi_print_extra_styles

	# Preserve the CGI content-width contract on wide screens only;
	# below 851px the layout is fluid and the menu becomes a drawer.
	# The reserve matches base.css: sidebar + gap + horizontal padding
	# (216px + 16px + 2x16px at 851-1100px, 248px + 24px + 2x24px above).
	cat << EOF
<style type="text/css">
@media (min-width: 851px) and (max-width: 1100px) {
    #world { min-width: calc(${_cgi_width}px + 264px); }
}
@media (min-width: 1101px) {
    #world { min-width: calc(${_cgi_width}px + 320px); }
}
</style>
EOF
}

skin_body_begin() {
	local title=$1 id=$2
	cat << EOF
<div id="world">
<input type="checkbox" id="nav-toggle" aria-label="$(lang de:"Men&uuml;" en:"Menu")">
<div id="header">
<label for="nav-toggle" class="nav-toggle" role="button" aria-label="$(lang de:"Men&uuml;" en:"Menu")" title="$(lang de:"Men&uuml;" en:"Menu")"></label>
<h1><a href="https://freetz-ng.github.io" target="_blank" class="logo">Freetz-NG</a>&nbsp;<a id="about" href="/cgi-bin/about.cgi" target="_blank">&ndash;</a>&nbsp;<span class="title">$(html "$title")</span></h1>
EOF
if [ -n "$_CGI_HELP" ]; then
	echo "<a class='help' href='$(html "$_CGI_HELP")'>$(lang de:"Hilfe" en:"Help")</a>"
fi
	cat << EOF
</div>
<label for="nav-toggle" class="nav-backdrop"></label>
<div id="container">
EOF

	echo "<aside id='sidebar'>"
	_cgi_print_menu "$id"
	echo "</aside>"

	echo "<div id='content'>"
}

skin_body_end() {
	cat << EOF
</div>
</div>
<div id="footer">
<span class="datetime" title="$(lang de:"Systemzeit des Routers" en:"Router's system time")">$(date +'$(lang de:"%d.%m.%Y" en:"%m/%d/%Y") %H:%M')</span>&nbsp;&ndash;
<span class="uptime" title="Uptime">$(uptime | sed -E 's/.*(up.*), *load.*/\1/')</span>
$([ "$isauth" = 1 ] && echo "&nbsp;&ndash; <span class=\"opt\">$(_cgi_print_session_timeout)</span>")
<span class="version">$([ -f /etc/.freetz-version ] && html < /etc/.freetz-version)</span>
</div>
</div>
EOF
}

skin_sec_begin() {
	echo "<h1>$(html "$1")</h1>"
}

skin_sec_end() {
	:
}
