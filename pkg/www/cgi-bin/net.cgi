#!/bin/sh
echo "Content-Type: text/html"
echo ""

IF=eth0

echo "<html><body><h2>Netwerk</h2>"

IP=$(ip addr show $IF | awk '/inet /{print $2}')
GW=$(ip route | awk '/default/{print $3}')

echo "<p>Interface: $IF</p>"
echo "<p>IP: $IP</p>"
echo "<p>Gateway: $GW</p>"

echo "<form>"
echo "IP/CIDR: <input name=ip><br>"
echo "Gateway: <input name=gw><br>"
echo "<input type=submit value='Apply'>"
echo "</form>"

if echo "$QUERY_STRING" | grep -q ip=; then
  NEWIP=$(echo "$QUERY_STRING" | sed 's/.*ip=\([^&]*\).*/\1/')
  NEWGW=$(echo "$QUERY_STRING" | sed 's/.*gw=\([^&]*\).*/\1/')

  ip addr flush dev $IF
  ip addr add $NEWIP dev $IF
  ip route add default via $NEWGW
fi

echo "</body></html>"

