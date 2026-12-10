#!/data/data/com.termux/files/usr/bin/bash
export PATH=/data/data/com.termux/files/usr/bin:$PATH
H="$HOME"; B="/data/data/com.termux/files/usr/bin"
termux-wake-lock 2>/dev/null
pgrep crond >/dev/null || nohup crond >/dev/null 2>&1 &
$B/bash $H/vex-services.sh
$B/bash $H/vex-github-sync.sh >/dev/null 2>&1 &
