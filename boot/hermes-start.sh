#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
sleep 10
~/hermes-autostart.sh
setsid nohup ~/system-watchdog.sh >/dev/null 2>&1 < /dev/null &
