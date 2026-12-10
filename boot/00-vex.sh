#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
pgrep -f "runsvdir $PREFIX/var/service" >/dev/null || \
  nohup "$PREFIX/bin/runsvdir" "$PREFIX/var/service" >/dev/null 2>&1 &
sleep 5
sv up "$PREFIX/var/service/hermes-gateway" 2>/dev/null || true
