#!/data/data/com.termux/files/usr/bin/bash
B="/data/data/com.termux/files/usr/bin"
$B/curl -s --max-time 8 -H "Tags: warning" -H "Title: VEX Alert" \
  -d "VEX: $1 — $(date +%H:%M)" https://ntfy.sh/vex-alerts >/dev/null 2>&1
