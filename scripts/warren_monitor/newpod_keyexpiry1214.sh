echo "== $(date -u +%FT%TZ) pod uptime $(cut -d. -f1 /proc/uptime) s"
L=/root/supervisor/logs/warren.log
echo "== gateway health: $(curl -s -m 5 http://127.0.0.1:18789/health | grep -oE '"uptime":[0-9]+')"
echo "== /status/warren: $(curl -s -m 5 http://127.0.0.1:9999/status/warren | tr -d '\n' | cut -c1-260)"
echo "== node procs:"; ps -eo pid,ppid,lstart,etimes,args --sort=pid | grep -E 'node warren_gateway|warren_supervisor.py' | grep -v grep | cut -c1-120
echo "== cloudflared count: $(pgrep -fc '^cloudflared tunnel')"
echo "== supervisor: $(curl -s -m 5 http://127.0.0.1:9999/status | python3 -c 'import sys,json; d=json.load(sys.stdin); s=d.get("services",d); s=s.values() if isinstance(s,dict) else s; s=list(s); print(len(s),"total",sum(1 for x in s if x.get("status")=="running"),"running")' 2>&1)"
K=$(grep '^ANTHROPIC_API_KEY=' /workspace/.env | cut -d= -f2- | tr -d '\r\n')
echo "== .env key: sha $(printf '%s' "$K" | sha256sum | cut -c1-10) len ${#K} mask ${K:0:14}...${K: -6} | .env mtime $(stat -c '%y %s' /workspace/.env | cut -c1-29) | /root/.env $(readlink /root/.env)"
echo "== /v1/models with .env key: HTTP $(curl -s -o /dev/null -w '%{http_code}' -m 15 https://api.anthropic.com/v1/models -H "x-api-key: $K" -H 'anthropic-version: 2023-06-01')"
NP=$(pgrep -f '^node warren_gateway' | head -1); PK=$(tr '\0' '\n' < /proc/$NP/environ | grep '^ANTHROPIC_API_KEY=' | cut -d= -f2-)
echo "== node $NP env key sha $(printf '%s' "$PK" | sha256sum | cut -c1-10) len ${#PK}"
echo "== warren.log size $(stat -c %s $L) | lines today $(grep -c '^\[2026-12-14T' $L)"
echo "== 401 lines (timestamped) by day since Dec 11:"; grep -E '^\[2026-12-1[1-4]T' $L | grep -E '401|authentication_error|invalid x-api-key' | cut -c2-11 | sort | uniq -c
echo "== strict auth today: $(grep -E '^\[2026-12-14T' $L | grep -cE 'authentication_error|invalid x-api-key|HTTP 401')"
echo "== last cost line: $(grep -E '\[cost\]' $L | tail -1 | cut -c1-80)"
echo "== last Round line: $(grep -E '\[heartbeat\].*Round' $L | tail -1 | cut -c1-90)"
echo "== SSE Chat today: $(grep -E '^\[2026-12-14T' $L | grep -c 'SSE Chat \[') | cost cap today: $(grep -E '^\[2026-12-14T' $L | grep -ci 'cost cap') | credit today: $(grep -E '^\[2026-12-14T' $L | grep -ci 'credit balance')"
echo "== restart-ish lines today (masked):"; grep -E '^\[2026-12-14T' $L | grep -iE 'listening|started|shutting|SIGTERM|restart|exit' | grep -vE 'glasses|speaker|lab_rtsp|lab_arm' | tail -8 | cut -c1-130
echo "== warren.log last 5:"; tail -5 $L | cut -c1-130
echo "== scheduled_restart.log tail 8 (masked):"; tail -8 /root/warren-gateway/logs/scheduled_restart.log | sed -E 's/reason:.*/reason: <omitted>/' | cut -c1-140
echo "== supervisor.log non-flapping since Dec 11 07:00:"; awk '$0 >= "[2026-12-11 07:00"' /root/supervisor/logs/supervisor.log | grep -vE 'lab_rtsp|lab_arm_tunnel|glasses_vlm|speaker_verify|homeassistant|continuous_capture|\[vision\]|\[audio\]' | tail -40 | cut -c1-130
echo "== memory: current $(( $(cat /sys/fs/cgroup/memory.current) / 1048576 )) MiB | $(tr '\n' ' ' < /sys/fs/cgroup/memory.events) | pids $(cat /sys/fs/cgroup/pids.current) | load $(cut -d' ' -f1-3 /proc/loadavg)"
echo "== guardian: $(curl -s -m 5 http://127.0.0.1:9999/status/trading_guardian | tr -d '\n' | cut -c1-200)"
echo "== go2rtc fds: $(ls /proc/$(pgrep -x go2rtc | head -1)/fd 2>/dev/null | wc -l)"
echo "== mount: $(ls /workspace/gia-corpus 2>&1 | wc -l) entries | $(grep -c 'Transport endpoint' /root/supervisor/logs/supervisor.log) transport lines all-log"
echo "== jobs: $(ls -t /root/warren-gateway/jobs | head -3 | tr '\n' ' ') | 271480 status: $(python3 -c 'import json;d=json.load(open("/root/warren-gateway/jobs/cc_async_1796967271480/job.json"));print(d.get("status"),d.get("cost"),d.get("exit_code"))' 2>&1 | cut -c1-80)"
echo "== KEYEXPIRY DONE $(date -u +%T)"
