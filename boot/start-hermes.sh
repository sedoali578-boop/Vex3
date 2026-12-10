#!/data/data/com.termux/files/usr/bin/bash
# ═══════════════════════════════════════════════════════
#  Hermes Master Controller — النسخة النهائية v2
#  المتحكم الأساسي للمنظومة — يعمل عند إقلاع الهاتف
#  كل مكوّن يُقلع فقط إن لم يكن حيًا (آمن للتكرار)
# ═══════════════════════════════════════════════════════
termux-wake-lock
LOG=~/boot-stack.log
alive() { curl -s -o /dev/null --max-time 3 "http://127.0.0.1:$1"; }
alive_in_container() { proot-distro login ubuntu -- bash -c "curl -s -o /dev/null --max-time 3 http://127.0.0.1:$1"; }

echo "── Hermes master start: $(date)" >> "$LOG"

# 1) الموجّه 9router :20128
if ! alive 20128; then
  nohup 9router -H 127.0.0.1 -p 20128 -n -l --skip-update > ~/9router.log 2>&1 < /dev/null &
  echo "  9router: قُلِع" >> "$LOG"; sleep 15
else echo "  9router: حي أصلًا" >> "$LOG"; fi

# 2) عقل المنظومة: Hermes Gateway (Telegram)
if ! proot-distro login ubuntu -- bash -c 'test -S /root/.hermes/gateway.sock' 2>/dev/null; then
# disabled by vex:   nohup proot-distro login ubuntu -- bash -c 'exec hermes gateway run' > ~/hermes-gateway.log 2>&1 < /dev/null &
  echo "  Gateway: قُلِعت" >> "$LOG"; sleep 20
else echo "  Gateway: حية أصلًا" >> "$LOG"; fi

# 3) واجهة التحكم: Dashboard :9120
if ! alive 9120; then
  nohup proot-distro login ubuntu -- bash -c 'exec hermes dashboard --no-open --port 9120' > ~/hermes-dashboard.log 2>&1 < /dev/null &
  echo "  Dashboard: قُلِع (9120)" >> "$LOG"; sleep 10
else echo "  Dashboard: حي أصلًا" >> "$LOG"; fi

# 4) النفق الخارجي (التوكن من ملف منفصل — لا يظهر في السكربت)
TOKEN=$(cat ~/.cloudflared-token 2>/dev/null)
if [ -n "$TOKEN" ] && [ "$TOKEN" != "ضع_التوكن_الجديد_هنا" ]; then
  if ! pgrep -f "cloudflared tunnel" > /dev/null; then
    nohup proot-distro login ubuntu -- bash -c "cloudflared tunnel run --token '$TOKEN'" > ~/cloudflared.log 2>&1 < /dev/null &
    echo "  Cloudflare Tunnel: قُلِع" >> "$LOG"
  else echo "  Tunnel: حي أصلًا" >> "$LOG"; fi
else echo "  Tunnel: تخطّي — لا توكن صالح في ~/.cloudflared-token" >> "$LOG"; fi

# 5) OpenClaw Gateway :18789
if ! alive_in_container 18789; then
  nohup proot-distro login ubuntu -- bash -c 'exec openclaw gateway run' > ~/openclaw.log 2>&1 < /dev/null &
  echo "  OpenClaw: قُلِع" >> "$LOG"
else echo "  OpenClaw: حي أصلًا" >> "$LOG"; fi

# 6) FreeLLMAPI :3001
if ! alive 3001; then
  nohup proot-distro login ubuntu -- bash -c 'cd /root/freellmapi && exec node server/dist/index.js' > ~/freellmapi.log 2>&1 < /dev/null &
  echo "  FreeLLMAPI: قُلِع" >> "$LOG"
else echo "  FreeLLMAPI: حي أصلًا" >> "$LOG"; fi

# 7) MausBot عبر pm2
pm2 resurrect > /dev/null 2>&1
echo "  MausBot: pm2 resurrect" >> "$LOG"

# 8) الجسر
pgrep -f "hermes-bridge" > /dev/null || nohup $HOME/hermes-bridge.sh > /dev/null 2>&1 < /dev/null &

echo "── Hermes master done: $(date)" >> "$LOG"
