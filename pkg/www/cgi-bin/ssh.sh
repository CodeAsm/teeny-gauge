#!/bin/sh
echo "Content-Type: text/html"
echo ""

RUNNING=0
pidof dropbear >/dev/null && RUNNING=1

case "$(echo "$QUERY_STRING" | cut -d= -f2)" in
  on)  dropbear ;;
  off) killall dropbear ;;
esac

echo "<html><head>"
echo "<link rel='stylesheet' href='/style.css'>"
echo "</head><body><main>"

echo "<div class='card'><h2>SSH</h2>"

if [ $RUNNING -eq 1 ]; then
  echo "<p>Status: <span class='status-on'>ON</span></p>"
else
  echo "<p>Status: <span class='status-off'>OFF</span></p>"
fi

echo "<a href='?cmd=on'><button>Start</button></a>"
echo "<a href='?cmd=off'><button>Stop</button></a>"

echo "</div></main></body></html>"