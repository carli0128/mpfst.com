L=/root/supervisor/logs/warren.log; cg=/sys/fs/cgroup
for i in 1 2 3 4; do echo "$(date -u +%T) local $(curl -s -o /dev/null -w '%{http_code} %{time_total}' -m 5 http://127.0.0.1:18789/health) backlog $(ss -ltn 'sport = :18789' | awk 'NR>1{print $2}')"; sleep 4; done
echo "last log: $(tail -1 $L | cut -c1-60)"
echo "mem $(( $(cat $cg/memory.current)/1048576 )) MiB file $(awk '/^file /{printf "%.2f",$2/2^30}' $cg/memory.stat) events $(tr '\n' ' ' < $cg/memory.events)"
echo "freezes 01:29-01:3x:"; grep -nE '^\[2026-12-11T01:(29|3)' $L | awk -F'[][]' '{ts=$2; split(ts,a,"T"); split(a[2],b,":"); s=b[1]*3600+b[2]*60+b[3]; if(prev && s-prev>=15 && prevline ~ /run_command/) printf "   %s gap %ds\n", substr(prevts,12,8), s-prev; prev=s; prevts=ts; prevline=$0}'
echo "01:26 turn last cost: $(grep -E '^\[2026-12-11T01:(2[6-9]|3)' $L | grep '\[cost\]' | tail -1 | cut -c1-60) | SSE Chat after 01:26: $(grep -E '^\[2026-12-11T01:(2[7-9]|3)' $L | grep -c 'SSE Chat \[')"
echo "rsync alive $(pgrep -xc rsync) | claude -p $(pgrep -fc '^claude -p') | pids $(cat $cg/pids.current)"
echo "supervised: $(curl -s -m 5 localhost:9999/status | python3 -c "import json,sys;s=json.load(sys.stdin)['services'];print(len(s),sum(1 for v in s.values() if v.get('status')=='running'),'warren rc',s['warren']['restart_count'],'guardian',s['trading_guardian']['pid'],s['trading_guardian']['restart_count'],'drafter rc',s['warren_drafter']['restart_count'])")"
echo "ws last: $(grep '\[ws\]' $L | tail -1 | cut -c1-80)"
