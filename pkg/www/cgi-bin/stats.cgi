#!/bin/sh
echo "Content-Type: application/json"
echo ""

CPU=$(awk '{u=$2+$4; t=$2+$4+$5} END {printf "%.1f", (u/t)*100}' /proc/stat)

MEM=$(awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END {printf "%.1f", (t-a)/t*100}' /proc/meminfo)

RX=$(cat /sys/class/net/eth0/statistics/rx_bytes 2>/dev/null)
TX=$(cat /sys/class/net/eth0/statistics/tx_bytes 2>/dev/null)

DISK=$(df / | awk 'NR==2 {print $5}' | tr -d '%')

echo "{"
echo "\"cpu\": $CPU,"
echo "\"mem\": $MEM,"
echo "\"disk\": $DISK,"
echo "\"rx\": $RX,"
echo "\"tx\": $TX"
echo "}"