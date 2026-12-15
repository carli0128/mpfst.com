echo "== NODEHOLD520 $(date -u +%T)"
for i in 1 2; do curl -s -o /dev/null -w 'local %{http_code} %{time_total}\n' -m 5 http://127.0.0.1:18789/health; done
P=$(ss -ltnp 2>/dev/null | grep ":18789 " | grep -oE "pid=[0-9]+" | cut -d= -f2 | head -1)
echo "-- :18789 owner: $(ss -ltnp 2>/dev/null | grep ':18789 ' | sed -E 's/users:\(\(//; s/\)\).*//' | awk '{print $1,$2,$3,$4,$NF}')"
if [ -d /proc/$P ]; then
  read u1 s1 < <(awk '{print $14,$15}' /proc/$P/stat); sleep 5; read u2 s2 < <(awk '{print $14,$15}' /proc/$P/stat)
  echo "-- $P alive: $(ps -o ppid=,etimes=,stat=,rss=,nlwp= -p $P) | cpu ticks/5s user $((u2-u1)) sys $((s2-s1)) (500 = one core) | fds $(ls /proc/$P/fd | wc -l) | children $(pgrep -cP $P)"
  echo "-- $P threads in R: $(grep -l '^State:.R' /proc/$P/task/*/status 2>/dev/null | wc -l) of $(ls /proc/$P/task | wc -l)"
else echo "-- $P GONE (port free?)"; fi
echo "-- /status warren: $(curl -s -m 5 http://127.0.0.1:9999/status | python3 -c "import sys,json; d=json.load(sys.stdin); s=d['services'] if isinstance(d,dict) and 'services' in d else d; s=s if isinstance(s,list) else list(s.values()); w=[x for x in s if x.get('name')=='warren'][0]; print({k:w.get(k) for k in ('status','pid','uptime_seconds','restart_count','last_exit_code','backoff')},'| running',sum(1 for x in s if x.get('status')=='running'),'of',len(s))" 2>&1 | cut -c1-170)"
S=/root/supervisor/logs/supervisor.log; W='^\[2026-12-15 (22:(1[3-9]|[2-5][0-9])|23:)'
echo "-- warren restart chain since 22:13: Started x$(grep -E "$W" $S | grep -c '\[warren\] Started') | first $(grep -E "$W" $S | grep '\[warren\] Started' | head -1 | cut -c2-20) | last $(grep -E "$W" $S | grep '\[warren\] Started' | tail -1 | cut -c2-20,32-60) | last 4 lines:"
grep -E "$W" $S | grep '\[warren\]' | tail -4 | cut -c1-100
echo "-- other services' lines since 22:13 (excl flappers + warren): $(grep -E "$W" $S | grep -vE 'homeassistant|vision|audio|speaker_verify|glasses_vlm|lab_rtsp|lab_arm_tunnel|\[warren\]' | wc -l)"
grep -E "$W" $S | grep -vE 'homeassistant|vision|audio|speaker_verify|glasses_vlm|lab_rtsp|lab_arm_tunnel|\[warren\]' | tail -5 | cut -c1-110
L=/root/supervisor/logs/warren.log
echo "-- EADDRINUSE today: $(grep -c EADDRINUSE $L) last $(grep EADDRINUSE $L | tail -1 | cut -c2-20) | bootstrap COMPLETE today: $(grep -c 'Brain bootstrap COMPLETE' $L) | last log: $(tail -1 $L | cut -c1-90)"
echo "-- since 20:56: heartbeat Rounds $(awk '$1>"[2026-12-15T20:56"' $L | grep -c '\[heartbeat\].*Round') | SSE Chat $(awk '$1>"[2026-12-15T20:56"' $L | grep -c 'SSE Chat \[') | cost lines $(awk '$1>"[2026-12-15T20:56"' $L | grep -c '\[cost\]') | notify $(awk '$1>"[2026-12-15T20:56"' $L | grep -c '\[notify\]')"
echo "-- backlog: $(ss -ltn 2>/dev/null | awk '$4 ~ /:18789$/ {print $2"/"$3}') | estab to :18789: $(ss -tn 2>/dev/null | grep -c ':18789 ')"
echo "-- cgroup $(awk '{printf "%d MiB",$1/1048576}' /sys/fs/cgroup/memory.current) | $(tr '\n' ' ' < /sys/fs/cgroup/memory.events)| pids $(cat /sys/fs/cgroup/pids.current) | load $(cut -d' ' -f1-3 /proc/loadavg)"
echo "-- node procs $(pgrep -x node | wc -l) (pid:etimes,stat,rss): $(for p in $(pgrep -x node); do printf '%s ' "$p:$(ps -o etimes=,stat=,rss= -p $p | awk '{printf "%s,%s,%dMB",$1,$2,$3/1024}')"; done)"
echo "-- cloudflared $(pgrep -xc cloudflared) | mount $(ls /workspace/gia-corpus 2>/dev/null | wc -l) entries | watchdog ALERT $(grep -c ALERT /root/supervisor/logs/fuse_watchdog.log)"
echo "== NODEHOLD520 DONE $(date -u +%T)"
