L=/root/supervisor/logs/warren.log
echo "== FRZ $(date -u +%T)"
echo "-- memory: current $(( $(cat /sys/fs/cgroup/memory.current)/1048576 )) MiB; events: $(grep -E '^(max|oom|oom_kill) ' /sys/fs/cgroup/memory.events | tr '\n' ' ')| pids $(cat /sys/fs/cgroup/pids.current) | load $(cut -d' ' -f1-3 /proc/loadavg)"
echo "-- node: $(ps -o pid=,ppid=,stat=,etimes=,rss=,pcpu=,comm= -p 727386 2>/dev/null || echo GONE) | sh: $(ps -o pid=,stat=,etimes= -p 727385 2>/dev/null || echo GONE)"
echo "-- node children: $(ps -o pid=,stat=,etimes=,comm= --ppid 727386 2>/dev/null | tr '\n' ';' | cut -c1-200)"
for i in 1 2 3; do curl -s -o /dev/null -w "local %{http_code} %{time_total}s\n" -m 5 http://127.0.0.1:18789/health; sleep 2; done
echo "-- status warren: $(curl -s -m 5 http://127.0.0.1:9999/status | tr ',' '\n' | grep -A5 '"warren":' | tr -d ' ' | tr '\n' ' ' | cut -c1-160)"
echo "-- cloudflared: $(pgrep -c cloudflared) | listen 18789: $(ss -ltn 2>/dev/null | grep -c ':18789 ') | established 18789: $(ss -tn state established 2>/dev/null | grep -c ':18789')"
echo "-- warren.log size $(stat -c %s $L) mtime $(stat -c %y $L | cut -c1-19); last 8 lines:"; tail -8 $L | sed -E 's/(Executing: [a-z_]+).*/\1/; s/(SSE Chat \[[^]]*\]).*/\1/' | cut -c1-140
echo "-- last 4 tool lines:"; grep -nE '\[tool\] Executing' $L | tail -4 | sed -E 's/(Executing: [a-z_]+).*/\1/' | cut -c1-110
echo "-- lines since 15:35 count: $(awk '$1 > "[2026-12-14T15:35"' $L | grep -c '^\[2026')"
echo "-- supervisor.log tail 3:"; tail -3 /root/supervisor/logs/supervisor.log | cut -c1-140
echo "-- cftunnel.log tail 3 (cut):"; tail -3 /root/supervisor/logs/cftunnel.log 2>/dev/null | cut -c1-150
echo "FRZ DONE $(date -u +%T)"
