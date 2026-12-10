#!/data/data/com.termux/files/usr/bin/bash
termux-wake-lock
sleep 10
~/bin/mikroo-guard start >/dev/null 2>&1 &
