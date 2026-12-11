L=/root/supervisor/logs/warren.log; G=/root/warren-gateway; cg=/sys/fs/cgroup; C=/root/warren-gateway/cc_logs
echo "== FU467 $(date -u +%T)"
echo "-- hour 23 Dec10 FINAL Round/Running: $(grep '^\[2026-12-10T23' $L | grep -c '\[heartbeat\].*Round') / $(grep '^\[2026-12-10T23' $L | grep -c '\[heartbeat\] Running')"
echo "-- hour 00 Dec11 so far Round/Running: $(grep '^\[2026-12-11T00' $L | grep -c '\[heartbeat\].*Round') / $(grep '^\[2026-12-11T00' $L | grep -c '\[heartbeat\] Running')"
echo "-- Dec10 FINAL per-hour Round/Running 12-23:"; for h in 12 13 14 15 16 17 18 19 20 21 22 23; do printf "  %s:%s/%s" $h "$(grep "^\[2026-12-10T$h" $L | grep -c '\[heartbeat\].*Round')" "$(grep "^\[2026-12-10T$h" $L | grep -c '\[heartbeat\] Running')"; done; echo
echo "-- rte_refresh history: count $(grep -c '\[heartbeat\] Running: .*(rte_refresh)' $L) first: $(grep '\[heartbeat\] Running: .*(rte_refresh)' $L | head -1 | cut -c1-25)"
echo "-- heartbeat_config.json: $(stat -c '%y %s' $G/heartbeat_config.json 2>/dev/null | cut -c1-19,36-) rte_refresh refs: $(grep -c rte_refresh $G/heartbeat_config.json 2>/dev/null) task ids: $(python3 -c "
import json;d=json.load(open('$G/heartbeat_config.json'));t=d.get('tasks',d)
print(len(t), ' '.join(sorted(t.keys())) if isinstance(t,dict) else ' '.join(sorted(x.get('id','?') for x in t)))" 2>/dev/null | cut -c1-160)"
echo "-- Thinking block error: total $(grep -c 'Thinking block error' $L) first: $(grep 'Thinking block error' $L | head -1 | cut -c1-25) last: $(grep 'Thinking block error' $L | tail -1 | cut -c1-25)"
echo "-- cannot fork / EAGAIN: warren.log $(grep -ciE 'cannot fork|EAGAIN' $L) last: $(grep -iE 'cannot fork|EAGAIN' $L | tail -1 | cut -c1-25) | supervisor.log $(grep -ciE 'cannot fork|EAGAIN' /root/supervisor/logs/supervisor.log 2>/dev/null) last: $(grep -iE 'cannot fork|EAGAIN' /root/supervisor/logs/supervisor.log 2>/dev/null | tail -1 | cut -c1-21)"
echo "-- turns since 00:20 (start lastcost rounds):"
grep -E '^\[2026-12-11T00:[2-5][0-9].*(SSE Chat \[|\[cost\] SSE round)' $L | awk '/SSE Chat/{if(t)print "  "t" "c" "r; t=substr($1,2,19); c=0; r=0} /\[cost\]/{c=$NF; r=$5} END{if(t)print "  "t" "c" "r}'
printf -- "-- ws lines per minute 00:20-00:33: "; for m in 20 21 22 23 24 25 26 27 28 29 30 31 32 33; do printf "%s " "$(grep -c "^\[2026-12-11T00:$m.*\[ws\]" $L)"; done; echo; echo "  last ws: $(grep '\[ws\]' $L | tail -1 | cut -c1-80)"
echo "-- survey2cad tree (rss etimes pcpu pid ppid comm | argv0 nargs):"
for p in $(pgrep -f 'survey2cad|gia_draft|run_revise|bakeoff|preflight'); do a=$(tr '\0' ' ' < /proc/$p/cmdline 2>/dev/null | awk '{print $1}'); n=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | wc -l); echo "  $(ps -o rss=,etimes=,pcpu=,pid=,ppid=,comm= -p $p 2>/dev/null) | $(basename "$a" 2>/dev/null) nargs=$n"; done
echo "-- alive?: $(for p in 2426562 2426561 2597068 2634922; do [ -d /proc/$p ] && printf "%s:yes " $p || printf "%s:no " $p; done)"
echo "-- memory: current $(( $(cat $cg/memory.current)/1048576 )) MiB anon $(awk '/^anon /{printf "%.2f",$2/2^30}' $cg/memory.stat) GiB file $(awk '/^file /{printf "%.2f",$2/2^30}' $cg/memory.stat) GiB | events: $(tr '\n' ' ' < $cg/memory.events)| pids $(cat $cg/pids.current)"
echo "-- cc_logs: by-name dec10 files $(ls $C | grep -c "cc_async_17969[0-4]" ) dec11-mtime $(find $C -maxdepth 1 -type f -newermt "2026-12-11 00:00:00" | wc -l) total $(ls $C | wc -l)"
echo "-- 445755 job/exit/review (selected keys only):"; python3 - <<'PY'
import json,os
d='/root/warren-gateway/jobs/cc_async_1796941445755'
keys=['status','cost','costUsd','cost_usd','exitCode','exit_code','code','signal','verdict','score','deadlineAt','finishedAt','endedAt','createdAt','timedOut','killed']
for f in ['job.json','exit.json','review.json']:
    p=os.path.join(d,f)
    if os.path.exists(p):
        try:
            j=json.load(open(p)); print(' ',f,{k:j.get(k) for k in keys if k in j})
        except Exception as e: print(' ',f,'parse-error',type(e).__name__)
    else: print(' ',f,'missing')
PY
echo "-- running jobs:"; for j in 1796945384067 1796948817227; do python3 -c "
import json;j=json.load(open('/root/warren-gateway/jobs/cc_async_$j/job.json'));print('  $j',j.get('status'),'cost',j.get('cost',j.get('costUsd')),'dl',str(j.get('deadlineAt',''))[11:19],'budget',j.get('budgetUsd',j.get('budget',j.get('maxBudgetUsd'))))"; done
echo "  384067 dir: $(ls $G/jobs/cc_async_1796945384067/ | tr '\n' ' ') events.jsonl lines $(wc -l < $G/jobs/cc_async_1796945384067/events.jsonl 2>/dev/null) mtime $(stat -c %y $G/jobs/cc_async_1796945384067/events.jsonl 2>/dev/null | cut -c12-19)"
echo "-- node: $(grep VmRSS /proc/1401101/status | awk '{print $2,$3}') fds $(ls /proc/1401101/fd | wc -l) | go2rtc fds $(ls /proc/1931922/fd | wc -l)"
echo "-- local health x3:"; for i in 1 2 3; do curl -s -o /dev/null -w '  %{http_code} %{time_total}\n' -m 5 http://127.0.0.1:18789/health; done; echo "  backlog: $(ss -ltn 'sport = :18789' | awk 'NR>1{print $2}')"
echo "-- last log line: $(tail -1 $L | cut -c1-60)"
a=$(awk '/usage_usec/{print $2}' $cg/cpu.stat); sleep 10; b=$(awk '/usage_usec/{print $2}' $cg/cpu.stat); echo "-- cgroup cpu 10s: $(( (b-a)/100000 ))%"
echo "-- memory again: current $(( $(cat $cg/memory.current)/1048576 )) MiB | events: $(tr '\n' ' ' < $cg/memory.events)"
echo "== FU467 DONE $(date -u +%T)"
echo "-- orphan run_command children (ppid 1, comm grep/find/timeout/bash; rss etimes pid comm nargs):"
for p in $(pgrep -P 1 -x grep; pgrep -P 1 -x find; pgrep -P 1 -x timeout); do echo "  $(ps -o rss=,etimes=,pid=,comm= -p $p 2>/dev/null) nargs=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | wc -l)"; done
echo "-- 2615950 start: $(ps -o lstart= -p 2615950 2>/dev/null) | 2641506 start: $(ps -o lstart= -p 2641506 2>/dev/null)"
echo "== FU467b DONE $(date -u +%T)"
