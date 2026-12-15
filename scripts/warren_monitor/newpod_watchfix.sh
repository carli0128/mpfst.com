L=/root/supervisor/logs/warren.log; A='$1>"[2026-12-15T21:54:49"'
echo "== WATCHFIX $(date -u +%T)"
for i in $(seq 1 22); do
  C=$(curl -s -o /dev/null -w '%{http_code}' -m 4 http://127.0.0.1:18789/health); O=$(ss -ltnp 2>/dev/null | grep ':18789 ' | grep -oE 'pid=[0-9]+' | head -1)
  echo "$(date -u +%T) local $C | owner ${O:-none} | agents $(awk "$A" $L | grep -c '\[agent\] Sub-agent') trello $(awk "$A" $L | grep -c 'Executing: create_trello_card') | last: $(tail -1 $L | awk '{print $1,$2,$3}' | cut -c1-60)"
  [ $i -lt 22 ] && sleep 10
done
echo "-- agent / verify / trello lines after 21:54:49 (ts tag word; + the line following each create_trello_card):"
awk "$A" $L | grep -nE '\[agent\] Sub-agent|\[verify\] BLOCKED|Executing: create_trello_card|duplicate_prevented|\[trello\]' | awk -F: '{print $1}' > /tmp/wf_lines.$$ 2>/dev/null
awk "$A" $L > /tmp/wf_tail.$$; for n in $(grep -nE '\[agent\] Sub-agent|\[verify\] BLOCKED|Executing: create_trello_card' /tmp/wf_tail.$$ | cut -d: -f1 | head -12); do sed -n "${n}p" /tmp/wf_tail.$$ | awk '{split($4,a,"("); print "  ",$1,$2,$3,a[1],$5}' | cut -c1-120; if sed -n "${n}p" /tmp/wf_tail.$$ | grep -q 'create_trello_card'; then sed -n "$((n+1))p" /tmp/wf_tail.$$ | awk '{print "     next ->",$1,$2,$3,$4}' | cut -c1-110; fi; done; rm -f /tmp/wf_lines.$$ /tmp/wf_tail.$$
echo "-- supervisor warren lines after 21:54:49: $(awk '$0 > "[2026-12-15 21:54:50]"' /root/supervisor/logs/supervisor.log | grep -c '\[warren\]') $(awk '$0 > "[2026-12-15 21:54:50]"' /root/supervisor/logs/supervisor.log | grep '\[warren\]' | tail -2 | cut -c1-70 | paste -sd'|')"
echo "-- index running agents: $(python3 -c "import json; d=json.load(open('/root/warren-gateway/jobs/index.json')); it=d if isinstance(d,list) else list(d.values()); print([x.get('id') for x in it if str(x.get('id','')).startswith('agent_') and x.get('status')=='running'])" 2>&1 | cut -c1-150)"
echo "-- heartbeat Rounds after 21:54:49: $(awk "$A" $L | grep -c '\[heartbeat\].*Round') | SSE Chat $(awk "$A" $L | grep -c 'SSE Chat \[') | errors $(awk "$A" $L | grep -cE '\[fatal\]|\[error\]|Error:')"
echo "-- node $(ss -ltnp 2>/dev/null | grep ':18789 ' | grep -oE 'pid=[0-9]+' | cut -d= -f2 | head -1): $(ps -o etimes=,stat=,rss=,pcpu= -p $(ss -ltnp 2>/dev/null | grep ':18789 ' | grep -oE 'pid=[0-9]+' | cut -d= -f2 | head -1) 2>/dev/null) | backlog $(ss -ltn | awk '$4 ~ /:18789$/ {print $2"/"$3}') | apex $(curl -s -o /dev/null -w '%{http_code} %{time_total}' -m 8 https://warrenfreeman.io/health)"
echo "-- cgroup $(awk '{printf "%d MiB",$1/1048576}' /sys/fs/cgroup/memory.current) | oom_kill $(grep oom_kill /sys/fs/cgroup/memory.events | cut -d' ' -f2) | pids $(cat /sys/fs/cgroup/pids.current) | load $(cut -d' ' -f1-3 /proc/loadavg)"
echo "== WATCHFIX DONE $(date -u +%T)"
