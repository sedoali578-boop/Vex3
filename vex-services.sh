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
