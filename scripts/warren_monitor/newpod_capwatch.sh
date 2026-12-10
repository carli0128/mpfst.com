cg=/sys/fs/cgroup; L=/root/supervisor/logs/warren.log; C=/root/warren-gateway/cc_logs; G=/root/supervisor/logs/trading_guardian.log; J=/root/warren-gateway/jobs
echo "== $(date -u +%T) mem MiB: $(( $(cat $cg/memory.current) / 1048576 ))"; awk '$1=="anon"||$1=="file"||$1=="slab_reclaimable"{printf "%s %.2f GiB\n",$1,$2/1073741824}' $cg/memory.stat
echo "events: $(tr '\n' ' ' < $cg/memory.events)"; echo "pressure: $(head -1 $cg/memory.pressure)"; echo "pids: $(cat $cg/pids.current)"
echo "-- survey2cad tree (rss etimes pcpu pid ppid comm argv0 nargs)"
for p in $(pgrep -f 'survey2cad|gia_draft'); do ps -o rss=,etimes=,pcpu=,pid=,ppid=,comm= -p $p 2>/dev/null | tr '\n' ' '; a0=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | head -1); n=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | wc -l); echo " $(basename -- "${a0:-?}") nargs=$n"; done
echo "pgrep survey2cad: $(pgrep -fc survey2cad) bakeoff: $(pgrep -fc bakeoff) claude-p: $(pgrep -fc '^claude -p')"
echo "-- local x4 + backlog"; for i in 1 2 3 4; do curl -s -o /dev/null -w '%{http_code} %{time_total}\n' -m 5 http://127.0.0.1:18789/health; done; echo "backlog: $(ss -ltn | awk '$4 ~ /:18789$/{print $2}')"
echo "-- last 3 log lines"; tail -3 $L | cut -c1-90
echo "-- ws lines per minute 20:16-20:2x"; grep -E '^\[2026-12-10T20:(1[6-9]|2[0-9])' $L | grep '\[ws\]' | cut -c13-17 | sort | uniq -c
echo "-- last 3 ws lines"; grep '\[ws\]' $L | tail -3 | cut -c1-80
echo "node RSS: $(grep VmRSS /proc/1401101/status) fds: $(ls /proc/1401101/fd | wc -l)"
echo "-- FREEZES since 20:19 (gap>=15 after run_command)"
grep -E '^\[2026-12-10T20:' $L | awk -F'[][]' '{ts=substr($2,12,8); split(ts,t,":"); s=t[1]*3600+t[2]*60+t[3]; if (prev && s-prev>=15 && ts>="20:19:00" && prevline ~ /\[tool\] Executing: run_command/) printf "%s gap %ds\n", prevts, s-prev; prev=s; prevts=ts; prevline=$0}'
echo "-- turns since 20:00: start / last cost"
grep -E '^\[2026-12-10T2' $L | grep -E 'SSE Chat \[|\[cost\] SSE round' | awk '/SSE Chat \[/{if(t!="")print t, last; t=substr($1,2,19) " " $4; last=""} /\[cost\] SSE round/{last=substr($1,13,8) " " $4" "$5" "$6} END{print t, last}'
echo "-- markers (count only, per new cc_logs file, per term)"
for f in $(find $C -newermt '2026-12-10 19:53:00' -type f); do echo "$(basename $f): credit=$(grep -oi 'credit' $f | wc -l) insufficient=$(grep -oi 'insufficient' $f | wc -l) billing=$(grep -oi 'billing' $f | wc -l) strict=$(grep -ci 'credit balance is too low' $f)"; done
echo "-- guardian: $(curl -s -m 5 http://127.0.0.1:9999/status/trading_guardian | python3 -c 'import sys,json; d=json.load(sys.stdin); print(d.get("status"),d.get("pid"),d.get("restart_count"),d.get("uptime_seconds"))')"
echo "glog lines: $(wc -l < $G) dec10: $(grep -c '^2026-12-10' $G) positional: $(awk '/^2026-12-10 10:06:26/{f=1} f' $G | wc -l) errclass: $(awk '/^2026-12-10 10:06:26/{f=1} f' $G | grep -cE 'Traceback|Error|Exception|CRITICAL')"
grep '^2026-12-10' $G | tail -3 | awk '{print $1,$2,$3}'
echo "TRADING TURN dec10: $(grep -c 'TRADING TURN' $L) ts:"; grep 'TRADING TURN' $L | grep '^\[2026-12-10T' | tail -3 | grep -oE '^\[[^]]*\]'
for h in 19 20; do echo "hour $h: Round $(grep "^\[2026-12-10T$h" $L | grep -c '\[heartbeat\].*Round') Running $(grep "^\[2026-12-10T$h" $L | grep -c '\[heartbeat\] Running')"; done
echo "-- 478729:"; python3 - <<'PY'
import json,os,time
b='/root/warren-gateway/jobs/cc_async_1796926478729'
d=json.load(open(b+'/job.json')); print('status',d.get('status'),'cost',d.get('cost'),'exit',d.get('exitCode'))
o=b+'/output.txt'; print('out',os.path.getsize(o) if os.path.exists(o) else 'none')
e=b+'/events.jsonl'; print('evage',int(time.time()-os.path.getmtime(e)) if os.path.exists(e) else 'none', 'budget_warn', sum(1 for l in open(e) if 'budget_warning' in l) if os.path.exists(e) else 0)
PY
echo "cc_logs files dec10 jobs: $(ls $C | grep -cE 'cc_async_1796(8[89]|9)')"
sleep 20
echo "== +20s $(date -u +%T) mem MiB: $(( $(cat $cg/memory.current) / 1048576 ))"; awk '$1=="anon"||$1=="file"{printf "%s %.2f GiB\n",$1,$2/1073741824}' $cg/memory.stat; echo "events: $(tr '\n' ' ' < $cg/memory.events)"
ps -o rss=,etimes=,pcpu=,pid= -p 2504032 2>/dev/null || echo "child 2504032 gone"
echo "local: $(curl -s -o /dev/null -w '%{http_code} %{time_total}' -m 5 http://127.0.0.1:18789/health) backlog: $(ss -ltn | awk '$4 ~ /:18789$/{print $2}')"
echo "last log: $(tail -1 $L | cut -c1-80)"; echo "ws last min: $(grep -c "^\[$(date -u +%Y-%m-%dT%H:%M)" <(grep '\[ws\]' $L))"; echo "pids: $(cat $cg/pids.current)"
echo "FOLLOWUP DONE $(date -u +%T)"
