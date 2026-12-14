echo "== FREEZEWATCH489 $(date -u +%T)"
L=/root/supervisor/logs/warren.log
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
  h=$(curl -s -o /dev/null -w '%{http_code} %{time_total}' -m 5 http://127.0.0.1:18789/health)
  m=$(( $(cat /sys/fs/cgroup/memory.current) / 1048576 ))
  ev=$(grep -E '^(max|oom_kill) ' /sys/fs/cgroup/memory.events | tr '\n' ' ')
  last=$(tail -1 $L | cut -c1-64)
  echo "$(date -u +%T) local $h | mem ${m} MiB | ${ev}| last: $last"
  sleep 10
done
echo "-- backlog: $(ss -ltn 2>/dev/null | awk '$4 ~ /:18789$/ {print $2}')"
echo "-- top RSS 2: $(ps -eo rss,pid,comm --sort=-rss | head -3 | tail -2 | tr '\n' ';')"
echo "== FREEZEWATCH489 DONE $(date -u +%T)"
