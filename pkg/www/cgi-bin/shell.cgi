#!/bin/sh
echo "Content-Type: text/html"
echo ""

CMD=$(echo "$QUERY_STRING" | sed 's/.*cmd=\([^&]*\).*/\1/')

echo "<html><body><h2>Shell</h2>"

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

echo "</pre></body></html>"
