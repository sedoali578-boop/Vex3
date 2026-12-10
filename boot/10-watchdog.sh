#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
sleep 15
nohup bash ~/watchdog.sh >/dev/null 2>&1 &
