L=/root/supervisor/logs/warren.log
echo "== FREEZE RE-CHECK start $(date -u +%T)"
for i in 1 2 3 4 5; do
  echo "-- $(date -u +%T) local: $(curl -s -o /dev/null -w '%{http_code} %{time_total}' -m 5 http://127.0.0.1:18789/health) backlog $(ss -ltn 2>/dev/null | awk '$4 ~ /:18789$/ {print $2}') | last: $(tail -1 $L | cut -c1-60) | ws: $(grep '\[ws\]' $L | tail -1 | grep -oE '\([0-9]+ clients?\)') | mem $(( $(cat /sys/fs/cgroup/memory.current)/1048576 ))MiB oom_kill $(awk '/oom_kill /{print $2}' /sys/fs/cgroup/memory.events) pids $(cat /sys/fs/cgroup/pids.current)"
  [ $i -lt 5 ] && sleep 40
done
echo "== gaps >=15s since 03:24 (prev line run_command):"
grep -nE '^\[2026-12-1[01]T' $L | awk -F'[][]' '{full=substr($2,1,19); split(full,d,"T"); split(d[2],t,":"); day=substr(d[1],9,2)+0; s=day*86400+t[1]*3600+t[2]*60+t[3]; if (prev && full>="2026-12-11T03:24:00" && s-prevs>=15 && prevline ~ /\[tool\] Executing: run_command/) printf "%s gap %ds\n", substr(prevfull,6,14), s-prevs; prev=1; prevs=s; prevfull=full; prevline=$0}' | tail -20
echo "== dream_nightly lines hour 04 (masked):"; grep '^\[2026-12-11T04:' $L | grep dream_nightly | sed -E 's/(Round [0-9]+: [0-9]+ tool call\(s\)).*/\1/' | cut -c1-110 | head -16
echo "== heartbeat hour 04 so far:"; grep '^\[2026-12-11T04:' $L | grep -E '\[heartbeat\] \[[a-z_]+\] (Running|Round|Max rounds)|\[heartbeat\] Running|\[heartbeat\] Error' | sed -E 's/(Round [0-9]+: [0-9]+ tool call\(s\)).*/\1/' | cut -c1-100 | tail -16
echo "== run_command lines hour 04: $(grep '^\[2026-12-11T04:' $L | grep -c 'Executing: run_command') | hour 03 Round/Running: $(grep '^\[2026-12-11T03' $L | grep -c '\[heartbeat\].*Round') / $(grep '^\[2026-12-11T03' $L | grep -c '\[heartbeat\] Running') | hour 04: $(grep '^\[2026-12-11T04' $L | grep -c '\[heartbeat\].*Round') / $(grep '^\[2026-12-11T04' $L | grep -c '\[heartbeat\] Running') | hb Error total: $(grep -c '\[heartbeat\] Error' $L) | gcm Max dec11: $(grep '^\[2026-12-11' $L | grep -c 'gia_corpus_monitor.*Max rounds')"
echo "== cftunnel 04:0x: $(grep -c '2026-12-11T04:0' /root/supervisor/logs/cftunnel.log 2>/dev/null) 04:1x: $(grep -c '2026-12-11T04:1' /root/supervisor/logs/cftunnel.log 2>/dev/null) | ws/min hour 04: $(grep '^\[2026-12-11T04:' $L | grep '\[ws\]' | cut -c13-17 | sort | uniq -c | awk '{printf "%s:%s ",$2,$1}')"
echo "== chat turns after 03:24: $(awk '$1 > "[2026-12-11T03:24"' $L | grep -c 'SSE Chat \[') | last cost lines: $(awk '$1 > "[2026-12-11T03:24"' $L | grep -E '\[cost\] SSE round' | grep -oE '^\[[^]]*\] \[cost\] SSE round [0-9]+: ~\$[0-9.]+' | cut -c12-19,34-70 | tail -3 | tr '\n' ';')"
echo "== 341214 / 390744 job.json at $(date -u +%T):"; python3 - <<'PY'
import json,os
for j in ('1796950341214','1796955390744'):
    p=f'/root/warren-gateway/jobs/cc_async_{j}/job.json'
    try:
        d=json.load(open(p)); o=f'/root/warren-gateway/jobs/cc_async_{j}/output.txt'
        print(' ',j[-6:],'status',d.get('status'),'cost',d.get('cost'),'fin',d.get('finishedAt'),'exit',d.get('exitCode'),'dl',d.get('deadlineAt'),'out',os.path.getsize(o) if os.path.exists(o) else 'none')
    except Exception as e: print(' ',j[-6:],'err',type(e).__name__)
PY
echo "== claude -p alive: $(pgrep -fc '^claude -p') job_wrap: $(pgrep -fc job_wrap.sh) | index: $(python3 -c "import json;print(len(json.load(open('/root/warren-gateway/jobs/index.json'))))" 2>/dev/null)"
echo "== backups: $(ls -1t /workspace/warren-backups | head -3 | tr '\n' ' ') | autobackup last: $(tail -1 /root/warren-gateway/logs/autobackup.log 2>/dev/null | cut -c1-90)"
echo "== survey2cad child: $(ps -o pid=,rss=,etimes=,pcpu= -p 2731878 2>/dev/null | tr -s ' ') | anon $(awk '/^anon /{printf "%.1f",$2/1073741824}' /sys/fs/cgroup/memory.stat)GiB"
echo "RECHECK DONE $(date -u +%T)"
