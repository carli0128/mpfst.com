L=/root/supervisor/logs/warren.log
echo "== DREAM WATCH start $(date -u +%T)"
while :; do
  now=$(date -u +%H%M%S)
  echo "-- $(date -u +%T) local: $(curl -s -o /dev/null -w '%{http_code} %{time_total}' -m 5 http://127.0.0.1:18789/health) backlog $(ss -ltn 2>/dev/null | awk '$4 ~ /:18789$/ {print $2}') | last: $(tail -1 $L | cut -c1-60) | dream lines since 04:00: $(grep '^\[2026-12-11T04:' $L | grep -c dream_nightly) | ws clients: $(grep '\[ws\]' $L | tail -1 | grep -oE '\([0-9]+ clients?\)') | mem $(( $(cat /sys/fs/cgroup/memory.current)/1048576 ))MiB oom_kill $(awk '/oom_kill /{print $2}' /sys/fs/cgroup/memory.events)"
  [ "$now" -ge 041300 ] && break
  sleep 40
done
echo "== dream_nightly lines (hour 04, masked):"; grep '^\[2026-12-11T04:' $L | grep dream_nightly | sed -E 's/(Round [0-9]+: [0-9]+ tool call\(s\)).*/\1/' | cut -c1-110 | tail -8
echo "== gaps >=60s since 03:24 (prev line run_command):"
grep -nE '^\[2026-12-1[01]T' $L | awk -F'[][]' '{full=substr($2,1,19); split(full,d,"T"); split(d[2],t,":"); day=substr(d[1],9,2)+0; s=day*86400+t[1]*3600+t[2]*60+t[3]; if (prev && full>="2026-12-11T03:24:00" && s-prevs>=60 && prevline ~ /\[tool\] Executing: run_command/) printf "%s gap %ds\n", substr(prevfull,6,14), s-prevs; prev=1; prevs=s; prevfull=full; prevline=$0}'
echo "== heartbeat hour 04 so far:"; grep '^\[2026-12-11T04:' $L | grep -E '\[heartbeat\] \[[a-z_]+\] (Running|Round|Max rounds)|\[heartbeat\] Running|\[heartbeat\] Error' | sed -E 's/(Round [0-9]+: [0-9]+ tool call\(s\)).*/\1/' | cut -c1-100 | tail -12
echo "== cftunnel 04:0x cancels: $(grep -c '2026-12-11T04:0' /root/supervisor/logs/cftunnel.log 2>/dev/null)"
echo "== 341214 job.json at $(date -u +%T):"; python3 - <<'PY'
import json,os
j='/root/warren-gateway/jobs/cc_async_1796950341214/job.json'
try:
    d=json.load(open(j)); print(' status',d.get('status'),'cost',d.get('cost'),'fin',d.get('finishedAt'),'exit',d.get('exitCode'),'dl',d.get('deadlineAt'))
    o='/root/warren-gateway/jobs/cc_async_1796950341214/output.txt'; print(' out bytes',os.path.getsize(o) if os.path.exists(o) else 'none')
except Exception as e: print(' err',type(e).__name__)
PY
echo "== backups: $(ls -1t /workspace/warren-backups | head -3 | tr '\n' ' ') | autobackup last: $(tail -1 /root/warren-gateway/logs/autobackup.log 2>/dev/null | cut -c1-90)"
echo "DREAM WATCH DONE $(date -u +%T)"
