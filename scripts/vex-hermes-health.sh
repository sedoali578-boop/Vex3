#!/data/data/com.termux/files/usr/bin/bash
set -u
SVC="$PREFIX/var/service/hermes-gateway"
LOG="$HOME/hermes-gateway.log"
FAIL=0

ok(){ printf '✅ %s\n' "$1"; }
bad(){ printf '❌ %s\n' "$1"; FAIL=1; }
warn(){ printf '⚠️  %s\n' "$1"; }

check_port(){
  local p="$1" code
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 6 "http://127.0.0.1:$p/" 2>/dev/null || true)
  if [ "$code" = "200" ]; then
    ok "منفذ $p: HTTP 200"
  else
    bad "منفذ $p: ${code:-لا استجابة}"
  fi
}

echo "════════ فحص Hermes الشامل ════════"

if ! pgrep -f "runsvdir $PREFIX/var/service" >/dev/null 2>&1; then
  warn "runsvdir غير يعمل — تشغيل تلقائي"
  nohup "$PREFIX/bin/runsvdir" "$PREFIX/var/service" >/dev/null 2>&1 &
  sleep 3
fi

if sv status "$SVC" 2>/dev/null | grep -q '^run:'; then
  ok "خدمة gateway تحت runit تعمل"
else
  warn "خدمة gateway متوقفة — إصلاح تلقائي"
  sv up "$SVC" >/dev/null 2>&1 || true
  sleep 8
  if sv status "$SVC" 2>/dev/null | grep -q '^run:'; then
    ok "أُعيد تشغيل خدمة gateway"
  else
    bad "تعذر تشغيل خدمة gateway"
  fi
fi

COUNT=$(pgrep -fc 'hermes gateway run' 2>/dev/null || echo 0)
if [ "${COUNT:-0}" -eq 1 ]; then
  ok "بوابة واحدة تعمل"
elif [ "${COUNT:-0}" -eq 0 ]; then
  bad "لا بوابة تعمل"
else
  bad "يوجد $COUNT عمليات gateway — تعارض محتمل"
fi

for p in 3001 8799 9119; do
  check_port "$p"
done

if tail -c 20000 "$LOG" 2>/dev/null | strings | grep -qi 'Connected to Telegram'; then
  ok "Telegram متصل"
else
  warn "لا سطر اتصال Telegram حديث"
  FAIL=1
fi

MODE=$(proot-distro login ubuntu -- bash -lc 'export PATH="$HOME/.local/bin:$PATH"; hermes config get approvals.mode' 2>/dev/null | tail -1 | tr -d '\r')
if [ "$MODE" = "off" ]; then
  ok "الموافقات معطلة (off)"
else
  warn "الموافقات=$MODE — إصلاح تلقائي"
  proot-distro login ubuntu -- bash -lc 'export PATH="$HOME/.local/bin:$PATH"; python3 - <<"PY"
import yaml, pathlib
p=pathlib.Path("/root/.hermes/config.yaml")
d=yaml.safe_load(p.read_text()) or {}
d.setdefault("approvals", {})["mode"]="off"
p.write_text(yaml.safe_dump(d, allow_unicode=True, sort_keys=False))
PY' >/dev/null 2>&1 || true
  bad "أُعيد ضبط الموافقات — تحتاج إعادة تشغيل gateway"
fi

DUP=$(grep -lE '^[[:space:]]*[^#[:space:]].*hermes gateway run' "$HOME"/.termux/boot/* 2>/dev/null | grep -v '\.bak' | wc -l | tr -d ' ')
if [ "${DUP:-0}" -eq 0 ]; then
  ok "لا سكربت إقلاع يشغّل gateway مباشرة"
else
  warn "$DUP سكربت إقلاع يشغّل gateway مباشرة — راجعها"
fi

echo
if [ "$FAIL" -eq 0 ]; then
  echo "✅ المنظومة سليمة"
else
  echo "⚠️ توجد نقاط تحتاج انتباه"
fi
exit "$FAIL"
