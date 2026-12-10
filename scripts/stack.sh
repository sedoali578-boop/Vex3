#!/data/data/com.termux/files/usr/bin/bash
echo "=== [1/5] PostgreSQL ==="
if ! pg_isready -q 2>/dev/null; then
  pg_ctl -D $PREFIX/var/lib/postgresql start >/dev/null 2>&1
  sleep 2
  pg_isready -q && echo "[OK] PostgreSQL يعمل على 5432" || { echo "[FAIL] PostgreSQL لم يبدأ"; exit 1; }
else
  echo "[OK] PostgreSQL يعمل مسبقًا"
fi

echo "=== [2/5] FCC Server (8082) ==="
if curl -s -o /dev/null -w "" --max-time 2 http://127.0.0.1:8082/admin/api/status 2>/dev/null; then
  echo "[OK] FCC يعمل مسبقًا على 8082"
else
  nohup proot-distro login ubuntu -- bash -c "cd /root/free-claude-code && exec .venv/bin/fcc-server" > $HOME/.fcc/fcc-run.log 2>&1 &
  sleep 4
  curl -s -o /dev/null --max-time 3 http://127.0.0.1:8082/admin/api/status \
    && echo "[OK] FCC بدأ الآن" || echo "[WARN] FCC لم يستجب بعد — راجع ~/.fcc/fcc-run.log"
fi

if curl -s -o /dev/null --max-time 2 http://127.0.0.1:8787 2>/dev/null; then
else
  sleep 6
  curl -s -o /dev/null --max-time 3 http://127.0.0.1:8787 \
fi

echo "=== [4/5] فحص الصحة النهائي ==="
FCC=$(curl -s -o /dev/null -w "%{http_code}" --max-time 3 http://127.0.0.1:8082/admin/api/status)
ART=$(curl -s -o /dev/null -w "%{http_code}" --max-time 3 http://127.0.0.1:8787)


echo ""
echo "=========================================="
echo "  FCC  : http://127.0.0.1:8082/admin"
echo "=========================================="

pm2 resurrect > /dev/null 2>&1
sleep 12
FLL=$(curl -s -o /dev/null -w "%{http_code}" --max-time 4 http://127.0.0.1:3001/)
HER=$(curl -s -o /dev/null -w "%{http_code}" --max-time 4 http://127.0.0.1:9119/)
OC=$(curl -s -o /dev/null -w "%{http_code}" --max-time 4 http://127.0.0.1:18789/)
echo ""
echo "=========================================="
echo "  FreeLLMAPI : http://127.0.0.1:3001"
echo "  Hermes     : http://127.0.0.1:9119"
echo "=========================================="
