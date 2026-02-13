#!/bin/sh
echo "Content-Type: text/html"
echo ""

INITD="/etc/init.d/dropbear"
RUNNING=0

CMD=$(echo "$QUERY_STRING" | sed -n 's/.*cmd=\([^&]*\).*/\1/p')

if [ -x "$INITD" ]; then
  case "$CMD" in
    on)  "$INITD" start ;;
    off) "$INITD" stop ;;
  esac

  "$INITD" status >/dev/null 2>&1 && RUNNING=1
else
  pidof dropbear >/dev/null && RUNNING=1
fi

echo "<html><head>"
echo "<link rel='stylesheet' href='/style.css'>"
echo "</head><body><main>"

echo "<div class='card'><h2>SSH</h2>"

if [ $RUNNING -eq 1 ]; then
  echo "<p>Status: <span class='status-on'>ON</span></p>"
else
  echo "<p>Status: <span class='status-off'>OFF</span></p>"
fi

if [ ! -x "$INITD" ]; then
  echo "<p class='muted'>Init script not found at /etc/init.d/dropbear</p>"
fi

echo "<a href='?cmd=on'><button>Start</button></a>"
echo "<a href='?cmd=off'><button>Stop</button></a>"

echo "</div></main></body></html>"