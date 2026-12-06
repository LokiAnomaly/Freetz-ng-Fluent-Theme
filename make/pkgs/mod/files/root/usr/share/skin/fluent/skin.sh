skin_head() {
	local title=$1 id=$2
	local hname="$(hostname -s|html)"
	[ "$hname" != "fritz" ] && hname="&nbsp;&#64;${hname}" || hname=""
	cat << EOF
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$title&nbsp;&ndash; Freetz-NG${hname}</title>
<link rel="stylesheet" type="text/css" href="/style/fluent/base.css">
<link rel="stylesheet" type="text/css" href="/style/colorscheme.css">
EOF
	_cgi_print_extra_styles

	# Preserve the CGI content-width contract on wide screens only;
	# below 851px the layout is fluid and the menu becomes a drawer.
	cat << EOF
<style type="text/css">
#world {
    box-sizing: border-box;
    width: 100%;
    max-width: none;
}
@media (min-width: 851px) {
    #world {
        min-width: calc(${_cgi_width}px + 320px);
    }
}
</style>
EOF
}

skin_body_begin() {
	local title=$1 id=$2
	cat << EOF
<div id="world">
<input type="checkbox" id="nav-toggle" aria-hidden="true" tabindex="-1">
<div id="header">
<label for="nav-toggle" class="nav-toggle" role="button" aria-label="$(lang de:"Men&uuml;" en:"Menu")" title="$(lang de:"Men&uuml;" en:"Menu")"></label>
<h1><a href="https://freetz-ng.github.io" target="_blank" class="logo">Freetz-NG</a>&nbsp;<a id="about" href="/cgi-bin/about.cgi" target="_blank">&ndash;</a>&nbsp;<span class="title">$title</span></h1>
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
<span class="uptime" title="Uptime">$(uptime | sed -r 's/.*(up.*), *load.*/\1/')</span>
$([ "$isauth" = 1 ] && echo "&nbsp;&ndash; <span class=\"opt\">$(_cgi_print_session_timeout)</span>")
<span class="version">$(html < /etc/.freetz-version)</span>
</div>
</div>
EOF
}

skin_sec_begin() {
	echo "<h1>$1</h1>"
}

skin_sec_end() {
	:
}
