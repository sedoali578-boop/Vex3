#!/usr/bin/env bash
set -u

STAMP="$(date +%s)"
FILES=(
  "$HOME/.zshrc"
  "$HOME/.zprofile"
  "$HOME/.zshenv"
  "$HOME/.zlogin"
  "$HOME/.bashrc"
  "$HOME/.profile"
  "$HOME/stack.sh"
)

echo "== 1. تنظيف expor =="
for f in "${FILES[@]}"; do
  [ -f "$f" ] || continue

  if command grep -qE '(^|[[:space:]])expor([[:space:]]|$)' "$f"; then
    cp "$f" "$f.bak.$STAMP"
    sed -i -E 's/^([[:space:]]*)expor([[:space:]]|$)/\1export\2/' "$f"
    echo "أُصلح: $f"
  fi

  if command grep -qE '^[[:space:]]*(expor|export)[[:space:]]*$' "$f"; then
    cp "$f" "$f.bak.$STAMP"
    sed -i -E '/^[[:space:]]*(expor|export)[[:space:]]*$/d' "$f"
    echo "حُذف سطر فارغ: $f"
  fi
done

echo "== 2. إيقاف stack.sh =="
if [ -f "$HOME/.zshrc" ]; then
  cp "$HOME/.zshrc" "$HOME/.zshrc.bak.$STAMP"
  sed -i '/stack\.sh/ s/^[[:space:]]*/# disabled stack autoboot: /' "$HOME/.zshrc"
fi

echo "== 3. إيقاف 9router التلقائي =="
if [ -f "$HOME/.zshrc" ] && command grep -q '9router' "$HOME/.zshrc"; then
  sed -i '/9router/ s/^[[:space:]]*/# disabled 9router autostart: /' "$HOME/.zshrc"
  echo "تم تعطيل 9router"
fi

echo "== 4. إسكات إشعارات المهام =="
command grep -q 'setopt no_notify' "$HOME/.zshrc" || \
  echo 'setopt no_notify' >> "$HOME/.zshrc"

echo "== 5. غلاف vex النهائي =="
cat >> "$HOME/.zshrc" <<'ZSH'

# ===== Final vex wrapper v6 =====
vex() {
  local tmp htmp clean
  tmp=$(mktemp)
  htmp=$(mktemp)

  command vex "$@" >"$tmp" 2>&1 || true
  command grep -vEi \
    'quota|daily limit|rate limit|حصة|نفدت|انتهت الحصة|daily quota|لا سطر اتصال Telegram|killed.*9router' \
    "$tmp"
  rm -f "$tmp"

  if [ -f "$HOME/vex-hermes-health.sh" ]; then
    bash "$HOME/vex-hermes-health.sh" >"$htmp" 2>&1 || true
    clean="${htmp}.clean"

    command grep -vEi 'Telegram|حصة|quota|اتصال Telegram' "$htmp" >"$clean"

    if [ "$(command grep -c '⚠️' "$clean" || true)" -le 1 ]; then
      command grep -v 'توجد نقاط تحتاج انتباه' "$clean"
    else
      cat "$clean"
    fi

    rm -f "$htmp" "$clean"
  fi

  printf 'FCC 8082: HTTP %s\n' \
    "$(curl -s -o /dev/null -w '%{http_code}' --max-time 4 http://127.0.0.1:8082/ 2>/dev/null || true)"
}
ZSH

echo "== انتهى =="
