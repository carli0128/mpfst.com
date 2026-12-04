NP=$(pgrep -f '^node warren_gateway.mjs' | head -1)
echo "== $(date -u +%T) node pid $NP stat/pcpu/rss/etimes: $(ps -o stat=,pcpu=,rss=,etimes= -p $NP)"
echo "== health x3 (8 s timeout):"; for i in 1 2 3; do curl -s -m 8 -o /dev/null -w "HTTP %{http_code} %{time_total}s\n" localhost:18789/health; done
echo "== backlog 18789: $(ss -ltn | awk '$4 ~ /:18789$/ {print $2}') | established: $(ss -tn state established '( sport = :18789 )' | tail -n +2 | wc -l)"
echo "== children:"; ps -o pid,etimes,pcpu,args --ppid $NP | tail -n +2 | cut -c1-160
echo "== supervisor view: $(curl -s -m 5 localhost:9999/status/warren)"
echo "== warren.log last 8:"; tail -8 /root/supervisor/logs/warren.log | cut -c1-180
echo "== supervisor.log last 5 (non-churn):"; grep -vE '\[(homeassistant|vision|audio|lab_rtsp|lab_arm_tunnel|continuous_capture|speaker_verify)\]' /root/supervisor/logs/supervisor.log | tail -5
echo "== GWHANG DONE"
