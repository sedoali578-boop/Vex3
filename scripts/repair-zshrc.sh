#!/usr/bin/env bash
set -u

ZSHRC="$HOME/.zshrc"
STAMP="$(date +%s)"

cp "$ZSHRC" "$ZSHRC.safe.$STAMP"
echo "نسخة احتياطية: $ZSHRC.safe.$STAMP"

START=$(command grep -nE '^# =====.*vex' "$ZSHRC" | head -1 | cut -d: -f1)

[ -z "$START" ] && \
  START=$(command grep -n '^vex()' "$ZSHRC" | head -1 | cut -d: -f1)

echo "بداية الحذف: $START"

if [ -n "$START" ]; then
  sed -i "${START},\$d" "$ZSHRC"
  echo "حُذفت كتل vex من السطر $START إلى النهاية"
fi

if ! zsh -n "$ZSHRC"; then
  echo "❌ لا يزال هناك خطأ. أرسل:"
  nl -ba "$ZSHRC" | sed -n '1455,1480p'
  exit 1
fi

echo "✅ الملف سليم قبل الإضافة"

cat >> "$ZSHRC" <<'ZSH'

vex() {
  local tmp
  tmp=$(mktemp)
  command vex "$@" >"$tmp" 2>&1 || true
  command grep -vEi 'quota|حصة|Telegram|توجد نقاط تحتاج انتباه|killed.*9router' "$tmp"
  rm -f "$tmp"
  if [ -f "$HOME/vex-hermes-health.sh" ]; then
    bash "$HOME/vex-hermes-health.sh" 2>&1 | command grep -vEi 'Telegram|حصة|quota|توجد نقاط تحتاج انتباه'
  fi
  printf 'FCC 8082: HTTP %s\n' "$(curl -s -o /dev/null -w '%{http_code}' --max-time 4 http://127.0.0.1:8082/ 2>/dev/null || true)"
}
ZSH

if zsh -n "$ZSHRC"; then
  echo "✅ الملف سليم بعد الإضافة"
else
  echo "❌ خطأ بعد الإضافة. أرسل آخر 30 سطرًا:"
  nl -ba "$ZSHRC" | tail -30
  exit 1
fi
