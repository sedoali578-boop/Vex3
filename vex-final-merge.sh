#!/data/data/com.termux/files/usr/bin/bash
export PATH=/data/data/com.termux/files/usr/bin:$PATH
H="$HOME"; B="/data/data/com.termux/files/usr/bin"
PD="/data/data/com.termux/files/usr/bin/proot-distro"
echo "═══ VEX FINAL MERGE — الدمج الشامل النهائي ═══"

# ── 1) الإشعارات (ntfy.sh — بلا حزم) ──
$B/cat > $H/vex-notify.sh <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
B="/data/data/com.termux/files/usr/bin"
$B/curl -s --max-time 8 -H "Tags: warning" -H "Title: VEX Alert" \
  -d "VEX: $1 — $(date +%H:%M)" https://ntfy.sh/vex-alerts >/dev/null 2>&1
EOF
$B/chmod +x $H/vex-notify.sh
echo "✅ 1) الإشعارات جاهزة (vex-alerts)"

# ── 2) مفتاح Groq مدمج مباشرة ──
printf 'GROQ_API_KEY="%s"\n' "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" > $H/.groq-creds
$B/chmod 600 $H/.groq-creds
echo "✅ 2) مفتاح Groq حُفظ في ~/.groq-creds (صلاحية 600)"

# ── 3) vex-services.sh: مراقبة + إحياء + إشعار + فحص Groq ──
$B/cat > $H/vex-services.sh <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
export PATH=/data/data/com.termux/files/usr/bin:$PATH
H="$HOME"; B="/data/data/com.termux/files/usr/bin"
PD="/data/data/com.termux/files/usr/bin/proot-distro"
$B/curl -s -o /dev/null --max-time 5 http://127.0.0.1:3001/ || { \
  $PD login ubuntu -- bash -c 'cd /root/freellmapi && nohup npm run dev >/dev/null 2>&1 &'; \
  $B/bash $H/vex-notify.sh "FreeLLMAPI سقط وأُحيي"; }
$B/curl -s -o /dev/null --max-time 5 http://127.0.0.1:8799/ || { \
  $PD login ubuntu -- bash -c 'nohup openmausbot serve --lan >/dev/null 2>&1 &'; \
  $B/bash $H/vex-notify.sh "OpenMausBot سقط وأُحيي"; }
$B/curl -s -o /dev/null --max-time 5 http://127.0.0.1:9500/ || \
  $B/bash $H/vex-notify.sh "Hermes Suite لا يستجيب على 9500"
$B/curl -s -o /dev/null --max-time 5 http://127.0.0.1:9120/api/status || \
  $B/bash $H/vex-notify.sh "Hermes Dashboard لا يستجيب على 9120"
command -v openclaw >/dev/null && ! pgrep -f "openclaw" >/dev/null && { \
  nohup openclaw gateway >/dev/null 2>&1 & \
  $B/bash $H/vex-notify.sh "OpenClaw أُحيي"; }
GQ="⚠️ Groq: مفتاح مرفوض"
if [ -f "$H/.groq-creds" ]; then
  source "$H/.groq-creds"
  if $B/curl -s --max-time 10 https://api.groq.com/openai/v1/chat/completions \
    -H "Authorization: Bearer $GROQ_API_KEY" -H "Content-Type: application/json" \
    -d '{"model":"openai/gpt-oss-20b","messages":[{"role":"user","content":"ping"}],"max_tokens":5}' \
    | $B/grep -q "choices"; then GQ="✅ Groq يعمل"; fi
fi
echo "$(date +%H:%M) مراقبة كاملة | $GQ" >> $H/vex-auto.log
EOF
$B/chmod +x $H/vex-services.sh
$B/bash -n $H/vex-services.sh && echo "✅ 3) vex-services.sh محدّث وسليم"

# ── 4) OpenClaw: تثبيت خلفي إن لم يكن جارٍ أو مثبتًا ──
if command -v openclaw >/dev/null; then
  echo "✅ 4) OpenClaw مثبت: $(openclaw --version 2>/dev/null)"
elif ! pgrep -f "install.sh" >/dev/null; then
  nohup bash -c 'curl -fsSL https://openclaw.ai/install.sh | bash' \
    > $H/openclaw-install.log 2>&1 &
  echo "⏳ 4) تثبيت OpenClaw بالخلفية (PID: $!)"
else
  echo "⏳ 4) تثبيت OpenClaw جارٍ بالخلفية"
fi

# ── 5) اختبار Groq الفوري (gpt-oss-120b) ──
source $H/.groq-creds
R=$($B/curl -s --max-time 10 https://api.groq.com/openai/v1/chat/completions \
  -H "Authorization: Bearer $GROQ_API_KEY" -H "Content-Type: application/json" \
  -d '{"model":"openai/gpt-oss-120b","messages":[{"role":"user","content":"ping"}],"max_tokens":5}')
echo "$R" | $B/grep -q "choices" \
  && echo "✅ 5) Groq يستجيب — gpt-oss-120b مدمج بالمنظومة (بديل Goose Agent)" \
  || { echo "⚠️ 5) المفتاح مرفوض — رد الخدمة:"; echo "$R" | $B/head -c 200; echo ""; }

# ── 6) تشغيل المراقبة + إشعار الاكتمال ──
$B/bash $H/vex-services.sh
$B/bash $H/vex-notify.sh "الدمج الشامل اكتمل — Groq مدمج والمنظومة كاملة"
echo "═══ اكتمل كل شيء — السجل: ~/vex-auto.log ═══"
