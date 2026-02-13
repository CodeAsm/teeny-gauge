#!/bin/sh
echo "Content-Type: text/html"
echo ""

CMD=$(echo "$QUERY_STRING" | sed 's/.*cmd=\([^&]*\).*/\1/')

echo "<html><head>"
echo "<link rel='stylesheet' href='/style.css'>"
echo "</head><body>"
echo "<header>"
echo "  <nav>"
echo "    <a href='/cgi-bin/services.sh'>Services</a>"
echo "    <a href='/cgi-bin/net.sh'>Network</a>"
echo "    <a href='/cgi-bin/shell.sh'>Shell</a>"
echo "    <a href='/packages.html'>Packages</a>"
echo "    <a href='/stats.html'>Stats</a>"
echo "  </nav>"
echo "</header>"
echo "<main><div class=\"card\">"
echo "<h2>Shell</h2>"

echo "<form>"
echo "<select name=cmd>"
echo "<option value=ps>ps</option>"
echo "<option value=ip>ip addr</option>"
echo "<option value=df>df -h</option>"
echo "<option value=uptime>uptime</option>"
echo "</select>"
echo "<input type=submit>"
echo "</form><pre>"

case "$CMD" in
  ps) ps ;;
  ip) ip addr ;;
  df) df ;;
  uptime) uptime ;;
esac

echo "</pre></div></main></body></html>"
