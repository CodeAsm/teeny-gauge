#!/bin/sh
INITD="/etc/init.d/dropbear"
RUNNING=0
SSH_USERS=""

CMD=$(echo "$QUERY_STRING" | sed -n 's/.*cmd=\([^&]*\).*/\1/p')

if [ -n "$CMD" ]; then
  if [ -x "$INITD" ]; then
    case "$CMD" in
      on)  "$INITD" start >/dev/null 2>&1 ;;
      off) "$INITD" stop >/dev/null 2>&1 ;;
    esac
  fi
  echo "Status: 302 Found"
  echo "Location: /cgi-bin/ssh.sh"
  echo ""
  exit 0
fi

echo "Content-Type: text/html"
echo ""

if [ -x "$INITD" ]; then
  "$INITD" status >/dev/null 2>&1 && RUNNING=1
else
  pidof dropbear >/dev/null && RUNNING=1
fi

if [ $RUNNING -eq 1 ]; then
  # Count established connections to local port 22 from /proc/net/tcp
  SSH_USERS=$(awk 'NR>1 && $2 ~ /:0016$/ && $4 == "01" {c++} END {print c+0}' /proc/net/tcp 2>/dev/null)
fi


echo "<html><head>"
echo "<link rel='stylesheet' href='/style.css'>"
echo "</head><body>"
echo "<header>"
echo "  <nav>"
echo "    <a href='/cgi-bin/services.sh'>Services</a>"
echo "    <a href='/cgi-bin/net.sh'>Network</a>"
echo "    <a href='/cgi-bin/shell.sh'>Shell</a>"
echo "    <a href='/stats.html'>Stats</a>"
echo "  </nav>"
echo "</header>"
echo "<main><div class=\"card\"><h2>Services</h2></div>"
echo "<div class=\"card\"><h3>SSH</h3>"
if [ $RUNNING -eq 1 ]; then
  echo "<p>Status: <span class='status-on'>ON</span></p>"
  echo "<p>Connected users: ${SSH_USERS:-0}</p>"
else
  echo "<p>Status: <span class='status-off'>OFF</span></p>"
fi

if [ ! -x "$INITD" ]; then
  echo "<p class='muted'>Init script not found at /etc/init.d/dropbear</p>"
fi

echo "<a href='?cmd=on'><button>Start</button></a>"
echo "<a href='?cmd=off'><button>Stop</button></a>"
echo "</div>"



echo "<div class=\"card\"><h3>httpd</h3>"
# Check if httpd is running by looking for its PID file or process
if [ -f /var/run/httpd.pid ]; then
  HTTPD_PID=$(cat /var/run/httpd.pid)
  if kill -0 $HTTPD_PID 2>/dev/null; then
	echo "<p>Status: <span class='status-on'>ON</span></p>"
  else
	echo "<p>Status: <span class='status-off'>OFF</span></p>"
  fi
else
  echo "<p>Status: <span class='status-off'>OFF</span></p>"
fi
echo "</div>"	


if command -v iperf3 >/dev/null 2>&1; then
  echo "<div class=\"card\"><h3>iperf3</h3>"
  if pgrep -x iperf3 >/dev/null 2>&1; then
    echo "<p>Status: <span class='status-on'>ON</span></p>"
    echo "<a href='?cmd=killiperf3'><button>Kill</button></a>"
  else
    echo "<p>Status: <span class='status-off'>OFF</span></p>"
  fi
  echo "</div>"
fi


echo "</main></body></html>"