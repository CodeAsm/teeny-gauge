#!/bin/sh
CMD=$(echo "$QUERY_STRING" | sed -n 's/.*cmd=\([^&]*\).*/\1/p')
SVCNAME=$(echo "$QUERY_STRING" | sed -n 's/.*svc=\([^&]*\).*/\1/p')

# Validate command - only allow known commands
case "$CMD" in
  start|stop|restart) ;;
  *) CMD="" ;;
esac

# Validate service name - only allow if it exists in /etc/init.d/ and is executable
if [ -n "$SVCNAME" ]; then
  if [ ! -x "/etc/init.d/$SVCNAME" ]; then
    SVCNAME=""
  fi
fi

# Process commands only if both service and command are valid
if [ -n "$CMD" ] && [ -n "$SVCNAME" ]; then
  "/etc/init.d/$SVCNAME" "$CMD" >/dev/null 2>&1
  # Render redirect page with JS
  echo "Content-Type: text/html"
  echo ""
  echo "<html><head>"
  echo "<script>window.location.href = '/cgi-bin/services.sh';</script>"
  echo "</head><body></body></html>"
  exit 0
fi

echo "Content-Type: text/html"
echo ""

# Function to check if service is running
is_running() {
  local svc=$1
  /etc/init.d/$svc status >/dev/null 2>&1
  return $?
}

# Function to get service info
get_service_info() {
  local svc=$1
  local info=""
  
  case "$svc" in
    dropbear)
      if is_running "$svc"; then
        local users=$(awk 'NR>1 && $2 ~ /:0016$/ && $4 == "01" {c++} END {print c+0}' /proc/net/tcp 2>/dev/null)
        info="Connected users: ${users:-0}"
      fi
      ;;
    httpd)
      if is_running "$svc"; then
        if [ -f /var/run/httpd.pid ]; then
          local pid=$(cat /var/run/httpd.pid)
          local cwd=$(grep "cwd:" /proc/$pid/status 2>/dev/null | awk '{print $NF}')
          info="Web root: ${cwd:-/www}"
        fi
      fi
      ;;
  esac
  
  echo "$info"
}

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
echo "<main><div class='card'><h2>Services</h2></div>"

# Iterate through all services in /etc/init.d/
if [ -d /etc/init.d ]; then
  for service in /etc/init.d/*; do
    if [ -x "$service" ] && [ -f "$service" ]; then
      svc_name=$(basename "$service")
      
      echo "<div class='card'><h3>$(echo "$svc_name" | awk '{print toupper(substr($0,1,1)) substr($0,2)}')</h3>"
      
      # Check if running
      if is_running "$svc_name"; then
        echo "<p>Status: <span class='status-on'>ON</span></p>"
        
        # Get service-specific info
        info=$(get_service_info "$svc_name")
        if [ -n "$info" ]; then
          echo "<p>$info</p>"
        fi
        
        echo "<a href='?svc=$svc_name&cmd=stop'><button>Stop</button></a>"
        echo "<a href='?svc=$svc_name&cmd=restart'><button>Restart</button></a>"
      else
        echo "<p>Status: <span class='status-off'>OFF</span></p>"
        echo "<a href='?svc=$svc_name&cmd=start'><button>Start</button></a>"
      fi
      
      echo "</div>"
    fi
  done
else
  echo "<p class='muted'>No services directory found at /etc/init.d</p>"
fi

echo "</main></body></html>"