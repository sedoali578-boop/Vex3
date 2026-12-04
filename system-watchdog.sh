#!/data/data/com.termux/files/usr/bin/bash
export PATH=/data/data/com.termux/files/usr/bin:$PATH
export LANG=C LC_ALL=C
H=/data/data/com.termux/files/home
SIGFILE="$H/.vex-last-sig"
LASTDAY=""

fingerprint() {
  cat "$H/hermes-autostart.sh" "$H/system-watchdog.sh" "$H/system-status.sh" \
      "$H/.zshrc" "$H/.termux/boot/"* 2>/dev/null | md5sum | cut -d' ' -f1
  proot-distro login ubuntu -- bash -c \
    'cat /root/.hermes/skills/*/SKILL.md /root/.hermes/.env /root/zapflow/.env /root/start-freellmapi.sh 2>/dev/null | md5sum' 2>/dev/null | cut -d' ' -f1
  pg_dumpall 2>/dev/null | md5sum | cut -d' ' -f1
}

while true; do
  # --- Priority 1: Claude Code (FCC 8082) ---
  curl -s -o /dev/null --max-time 3 http://127.0.0.1:8082/ || \
    setsid nohup proot-distro login ubuntu -- bash -c 'cd /root/free-claude-code && exec .venv/bin/fcc-server' >> "$H/hermes-autostart.log" 2>&1 < /dev/null &
  # --- Priority 2: Core ---
  curl -s -o /dev/null --max-time 3 http://127.0.0.1:9120/api/health || "$H/hermes-autostart.sh"
  # --- Log rotation ---
  find "$H" -maxdepth 1 -name "*.log" -size +5M -exec truncate -s 1M {} \; 2>/dev/null

  # --- AUTO-BACKUP ON ANY CHANGE ---
  SIG=$(fingerprint)
  OLD=$(cat "$SIGFILE" 2>/dev/null)
  TODAY=$(date +%Y%m%d)
  if [ "$SIG" != "$OLD" ]; then
    echo "[AUTO-VEX] Change detected $(date +%H:%M) — backing up automatically" >> "$H/vex-auto.log"
    "$H/vex" backup >> "$H/vex-auto.log" 2>&1; "$H/vex-github-sync.sh"; "$H/vex-services.sh"
    proot-distro login ubuntu -- bash -c "bash /root/supabase-sync.sh" 2>/dev/null
    echo "$SIG" > "$SIGFILE"
  fi
  # --- Daily safety backup (once per day) ---
  if [ "$TODAY" != "$LASTDAY" ] && [ ! -f "$H/vex-backups/.daily-$TODAY" ]; then
    "$H/vex" backup >> "$H/vex-auto.log" 2>&1; "$H/vex-github-sync.sh"; "$H/vex-services.sh"
    proot-distro login ubuntu -- bash -c "bash /root/supabase-sync.sh" 2>/dev/null
    touch "$H/vex-backups/.daily-$TODAY"
    LASTDAY="$TODAY"
  fi

  sleep 300
done
