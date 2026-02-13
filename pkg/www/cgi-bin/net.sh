#!/bin/sh
echo "Content-Type: text/html"
echo ""

IF=eth0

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
echo "<h2>Network Configuration</h2>"


# Get current network settings
CURRENT_IP=$(ip addr show $IF | awk '/inet /{print $2}')
CURRENT_GW=$(ip route | awk '/default/{print $3}')

# Split IP and CIDR
IP_ADDR=$(echo "$CURRENT_IP" | cut -d'/' -f1)
IP_CIDR=$(echo "$CURRENT_IP" | cut -d'/' -f2)

echo "<p><strong>Interface:</strong> $IF</p>"
echo "<p><strong>Current IP:</strong> $CURRENT_IP</p>"
echo "<p><strong>Current Gateway:</strong> $CURRENT_GW</p>"

# URL decode function (handles + and %XX encoding)
urldecode() {
  echo "$1" | sed 's/+/ /g; s/%2F/\//g; s/%2f/\//g'
}

# Process form submission
if echo "$QUERY_STRING" | grep -q "ip=\|gw="; then
  NEWIP=$(echo "$QUERY_STRING" | sed 's/.*ip=\([^&]*\).*/\1/')
  NEWGW=$(echo "$QUERY_STRING" | sed 's/.*gw=\([^&]*\).*/\1/')
  
  # URL decode
  NEWIP=$(urldecode "$NEWIP")
  NEWGW=$(urldecode "$NEWGW")
  
  echo "<div style='margin:10px 0; padding:10px; background:#fff3cd; border:1px solid #ffc107;'>"
  
  # Only change IP if provided
  if [ -n "$NEWIP" ] && [ "$NEWIP" != "" ]; then
    # Add /24 if no CIDR notation provided
    if ! echo "$NEWIP" | grep -q '/'; then
      NEWIP="$NEWIP/24"
      echo "<p>⚠ Added /24 subnet mask: $NEWIP</p>"
    fi
    
    ip addr flush dev $IF 2>&1
    if ip addr add $NEWIP dev $IF 2>&1; then
      echo "<p>✓ IP updated to: $NEWIP</p>"
      # Bring interface up
      ip link set $IF up
    else
      echo "<p>✗ Failed to set IP address</p>"
    fi
  fi
  
  # Only change gateway if provided
  if [ -n "$NEWGW" ] && [ "$NEWGW" != "" ]; then
    # Remove old default route
    ip route del default 2>/dev/null
    # Add new default route
    if ip route add default via $NEWGW 2>&1; then
      echo "<p>✓ Gateway updated to: $NEWGW</p>"
    else
      echo "<p>✗ Failed to set gateway (is it in the same subnet?)</p>"
    fi
  fi
  
  echo "<p><a href='/cgi-bin/net.sh'>Refresh</a></p>"
  echo "</div>"
fi

# Show form with current values split into separate fields
echo "<form id='netform' style='margin-top:20px;'>"
echo "<div class='inline'>"
echo "<label>IP Address: <input type='text' id='ipaddr' value='$IP_ADDR' placeholder='192.168.1.10'></label>"
echo "</div>"
echo "<div class='inline'>"
echo "<label>/ <input type='text' id='cidr' value='$IP_CIDR' placeholder='24' style='width:50px;'></label>"
echo "</div>"
echo "<br><br>"
echo "<label>Gateway: <input type='text' name='gw' value='$CURRENT_GW' placeholder='192.168.1.1'></label>"
echo "<br><br>"
echo "<input type='hidden' name='ip' id='combined_ip'>"
echo "<input type='submit' value='Apply Changes'>"
echo "<p style='color:#666; font-size:12px;'>Leave fields blank to keep current value.</p>"
echo "</form>"

# JavaScript to combine IP and CIDR before submission
echo "<script>"
echo "document.getElementById('netform').onsubmit = function() {"
echo "  var ip = document.getElementById('ipaddr').value;"
echo "  var cidr = document.getElementById('cidr').value;"
echo "  if (ip && ip !== '') {"
echo "    document.getElementById('combined_ip').value = ip + '/' + (cidr || '24');"
echo "  }"
echo "  return true;"
echo "};"
echo "</script>"
echo "</div></main>"
echo "</body></html>"
