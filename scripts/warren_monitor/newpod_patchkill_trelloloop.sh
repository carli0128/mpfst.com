cd /root/warren-gateway || exit 1
echo "== PATCHKILL $(date -u +%T)"
F=warren_tools_gia.mjs; B=$F.bak-20261215-trelloloop
cp -p $F $B && echo "-- backup: $(ls -la $B | awk '{print $5,$6,$7,$8,$9}') | sha $(sha256sum $B | cut -c1-12)"
echo "-- line 329 before: $(sed -n 329p $F)"
python3 - <<'PY'
import re,sys
p='/root/warren-gateway/warren_tools_gia.mjs'
s=open(p,encoding='utf-8').read()
old="      /^(\\d{4,5})\\s*\\|/,\n"; new="      /^(\\d{4,5})\\s*\\|/g,\n"
c=s.count(old); print('   occurrences of the non-global pattern line:',c)
if c!=1: print('   ABORT: expected exactly 1'); sys.exit(2)
lines=s.split('\n'); assert lines[328]==old.rstrip('\n'), 'line 329 mismatch: '+lines[328]
s2=s.replace(old,new); open(p,'w',encoding='utf-8').write(s2); print('   patched: +g on line 329')
PY
rc=$?; echo "-- patch rc $rc | line 329 after: $(sed -n 329p $F)"
echo "-- non-global exec loops left? lines 327-332 flags: $(sed -n '327,332p' $F | grep -oE '/[a-z]*,$' | paste -sd' ')"
echo "-- node --check: $(node --check $F 2>&1 | head -3; echo "rc=$?")"
echo "-- diff vs backup:"; diff $B $F | cut -c1-80
echo "-- file: $(stat -c '%s %y' $F | cut -c1-30) | import test: $(timeout 20 node --input-type=module -e "import('/root/warren-gateway/warren_tools_gia.mjs').then(m=>console.log('import ok, exports',Object.keys(m).length)).catch(e=>console.log('import FAILED',String(e).slice(0,120)))" 2>&1 | tail -1)"
if [ $rc -ne 0 ]; then echo "PATCH FAILED — not killing"; exit 3; fi
P=$(ss -ltnp 2>/dev/null | grep ':18789 ' | grep -oE 'pid=[0-9]+' | cut -d= -f2 | head -1)
read u1 s1 < <(awk '{print $14,$15}' /proc/$P/stat 2>/dev/null); sleep 3; read u2 s2 < <(awk '{print $14,$15}' /proc/$P/stat 2>/dev/null)
echo "-- port owner $P: $(ps -o ppid=,etimes=,stat=,rss= -p $P) | ticks/3s user $((u2-u1)) | /status $(curl -s -m 4 http://127.0.0.1:9999/status | python3 -c "import sys,json; w=json.load(sys.stdin)['services']['warren']; print(w.get('status'),w.get('pid'),'rc',w.get('restart_count'),'up',w.get('uptime_seconds'))" 2>/dev/null)"
if [ -n "$P" ] && [ $((u2-u1)) -ge 150 ]; then kill -KILL $P && echo "-- killed $P at $(date -u +%T)"; else echo "-- NOT a spinning owner (ticks $((u2-u1))) — not killing"; fi
sleep 2; echo "-- owner now: $(ss -ltnp 2>/dev/null | grep ':18789 ' | grep -oE 'pid=[0-9]+' || echo none)"
for i in $(seq 1 16); do
  C=$(curl -s -o /dev/null -w '%{http_code}' -m 4 http://127.0.0.1:18789/health); O=$(ss -ltnp 2>/dev/null | grep ':18789 ' | grep -oE 'pid=[0-9]+' | head -1)
  W=$(curl -s -m 4 http://127.0.0.1:9999/status | python3 -c "import sys,json; w=json.load(sys.stdin)['services']['warren']; print(w.get('status'),w.get('pid'),'rc',w.get('restart_count'),'up',w.get('uptime_seconds'))" 2>/dev/null)
  echo "$(date -u +%T) local $C | owner ${O:-none} | warren $W"; [ "$C" = "200" ] && break; sleep 10
done
P2=$(ss -ltnp 2>/dev/null | grep ':18789 ' | grep -oE 'pid=[0-9]+' | cut -d= -f2 | head -1)
[ -n "$P2" ] && echo "-- binder $P2: $(ps -o ppid=,lstart=,etimes=,stat=,rss= -p $P2) | key sha $(tr '\0' '\n' < /proc/$P2/environ | grep '^ANTHROPIC_API_KEY=' | cut -d= -f2- | tr -d '\n' | sha256sum | cut -c1-10) len $(tr '\0' '\n' < /proc/$P2/environ | grep '^ANTHROPIC_API_KEY=' | cut -d= -f2- | tr -d '\n' | wc -c)"
echo "-- apex from pod: $(curl -s -o /dev/null -w '%{http_code} %{time_total}' -m 10 https://warrenfreeman.io/health) | cloudflared $(pgrep -xc cloudflared) | backlog $(ss -ltn | awk '$4 ~ /:18789$/ {print $2"/"$3}')"
echo "-- supervisor warren tail 5:"; grep '\[warren\]' /root/supervisor/logs/supervisor.log | tail -5 | cut -c1-100
echo "-- warren.log last 4 (ts tag word):"; tail -4 /root/supervisor/logs/warren.log | awk '{split($4,a,"("); print $1,$2,$3,a[1]}' | cut -c1-110
echo "-- loaded module mtime check: new instance started after the patch? patch time vs Started: $(stat -c %y $F | cut -c12-19) vs $(grep '\[warren\] Started' /root/supervisor/logs/supervisor.log | tail -1 | cut -c13-20)"
echo "== PATCHKILL DONE $(date -u +%T)"
