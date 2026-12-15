L=/root/supervisor/logs/warren.log
for i in $(seq 1 10); do
  echo "$(date -u +%T) local $(curl -s -o /dev/null -w '%{http_code} %{time_total}' -m 6 http://127.0.0.1:18789/health) | recvq $(ss -ltn 'sport = :18789' | awk 'NR==2{print $2}') | last: $(tail -1 $L | cut -c1-70)"
  [ $i -lt 10 ] && sleep 14
done
echo "== apex from pod: $(curl -s -o /dev/null -w '%{http_code} %{time_total}' -m 10 https://warrenfreeman.io/health)"
echo "== node: $(ps -o pid=,stat=,etimes=,pcpu=,rss= -p 727386)"
echo "== children of 727386:"; ps -o pid=,etimes=,comm= --ppid 727386
echo "== run_command gaps>=20s since 16:30:"; grep -E '^\[2026-12-15T(16:[3-5]|17:[0-2])' $L | awk '{ts=substr($1,13,12); h=substr(ts,1,2); m=substr(ts,4,2); s=substr(ts,7,6); t=h*3600+m*60+s; if (p>0 && t-p>=20) printf "  %s -> %ds (%s %s)\n", pts, t-p, ptag, pw; p=t; pts=$1; ptag=$2; pw=$3}'
echo "== lines/min:"; for m in 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59; do printf "16:%s=%s " $m $(grep -c "^\[2026-12-15T16:$m" $L); done; for m in 00 01 02 03 04 05 06 07 08 09 10 11 12; do printf "17:%s=%s " $m $(grep -c "^\[2026-12-15T17:$m" $L); done; echo
echo "== hb Errors 16:3x-17:1x: $(grep -cE '^\[2026-12-15T(16:[3-5]|17:[0-1]).*\[heartbeat\] Error' $L) run_commands 16:3x-17:1x: $(grep -cE '^\[2026-12-15T(16:[3-5]|17:[0-1]).*Executing: run_command' $L) ws clients last: $(grep '\[ws\]' $L | tail -1 | cut -c1-60)"
echo "== agent steps today:"; grep -E '^\[2026-12-15T1[34].*\[agent\] Sub-agent .* (starting|completed)' $L | sed -E 's/(starting:).*/\1 <prompt omitted>/' | awk '{print $1,$4,$5,$6,$7,$8}' | tail -14
echo "== SSE Chat 16:xx-17:xx: $(grep -cE '^\[2026-12-15T1[67]:.*SSE Chat' $L) last cost: $(grep '\[cost\] SSE round' $L | tail -1 | cut -c1-60) COST CAP today: $(grep -cE '^\[2026-12-15T.*COST CAP' $L)"
echo "== mem $(( $(cat /sys/fs/cgroup/memory.current)/1048576 )) MiB $(grep -E '^(max|oom_kill) ' /sys/fs/cgroup/memory.events | tr '\n' ' ') pids $(cat /sys/fs/cgroup/pids.current)"
echo "== status: $(curl -s -m 5 http://127.0.0.1:9999/status | python3 -c "import sys,json; s=json.load(sys.stdin)['services']; print(' '.join('%s=%s/%s'%(k,v.get('pid'),v.get('restart_count')) for k,v in s.items() if k in ('warren','trading_guardian','continuous_capture','db_live','warren_drafter','cftunnel','fuse_watchdog')))" 2>&1 | cut -c1-200)"
echo HEALTHLOOP512 DONE
