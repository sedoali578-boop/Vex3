#!/data/data/com.termux/files/usr/bin/sh
export PATH="$HOME/bin:$PREFIX/bin:$PATH"
termux-wake-lock
nohup fcc-server > "$HOME/fcc-server.log" 2>&1 &
