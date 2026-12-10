L=/root/supervisor/logs/warren.log; G=/root/supervisor/logs/trading_guardian.log; cg=/sys/fs/cgroup; C=/root/warren-gateway/cc_logs; J=/root/warren-gateway/jobs
M="[2026-12-10T20:22"
aft() { awk -v m="$M" '$1 ~ /^\[2026/ && $1 > m' $L; }
probe() { echo "== $(date -u +%T) local:"; for i in 1 2 3 4; do curl -s -o /dev/null -w '%{http_code} %{time_total}s\n' -m 5 http://127.0.0.1:18789/health; done; echo "backlog: $(ss -ltn 2>/dev/null | awk '$4 ~ /:18789$/ {print $2}')"; echo "last log: $(tail -1 $L | cut -c1-90)"; }
probe
echo "== CREDIT(2) classification (cut 60):"; aft | grep -i credit | grep -vE '\[tool\] Executing|\[consciousness\]|\[notify\]|\[apns\]|\[task-engine\]|\[initiative\]|\[heartbeat\] NOTIFY' | cut -c1-60
echo "strict after M: $(aft | grep -ic 'credit balance is too low') anthropic-400 after M: $(aft | grep -i anthropic | grep -c ' 400')"
echo "== refusal/failover after M:"; echo "in-call refusal fallback: $(aft | grep -c 'in-call refusal fallback') Fable refusal: $(aft | grep -c 'Fable refusal') failover→: $(aft | grep -c 'vendor failover (double-refusal) →') answered: $(aft | grep -c '✅ vendor failover')"; aft | grep -oE 'vendor failover \([a-z0-9-]+\)' | sort | uniq -c; echo "all-log double-refusal failovers: $(grep -c 'vendor failover (double-refusal) →' $L) first: $(grep 'vendor failover (double-refusal) →' $L | head -1 | cut -c1-26)"
echo "== notify after M by level:"; aft | grep -oE '\[notify\] \[[a-z]+\]' | sort | uniq -c
echo "== hour 20 Round: $(grep '^\[2026-12-10T20' $L | grep -c '\[heartbeat\].*Round') Running: $(grep '^\[2026-12-10T20' $L | grep -c '\[heartbeat\] Running')  hour 21 so far Round: $(grep '^\[2026-12-10T21' $L | grep -c '\[heartbeat\].*Round') Running: $(grep '^\[2026-12-10T21' $L | grep -c '\[heartbeat\] Running')"
echo "gcm caps dec10: $(grep '^\[2026-12-10' $L | grep -c 'gia_corpus_monitor\] Max rounds') gia_ops caps: $(grep '^\[2026-12-10' $L | grep -c 'gia_ops\] Max rounds') hb Error: $(grep -c '\[heartbeat\] Error' $L)"
echo "== FREEZES since 20:58 (prev line run_command, gap>=15):"; grep -E '^\[2026-12-10T' $L | python3 -c '
import sys,re
prev=None;pl=""
for line in sys.stdin:
    m=re.match(r"\[2026-12-10T(\d\d):(\d\d):(\d\d)",line)
    if not m: continue
    t=int(m.group(1))*3600+int(m.group(2))*60+int(m.group(3))
    if prev is not None and t-prev>=15 and "[tool] Executing: run_command" in pl:
        pt=re.match(r"\[2026-12-10T(\d\d:\d\d:\d\d)",pl).group(1)
        if pt>="20:58:00": print(pt,"gap %ds"%(t-prev))
    prev=t;pl=line'
echo "== guardian:"; curl -s -m 5 http://127.0.0.1:9999/status | python3 -c 'import sys,json;d=json.load(sys.stdin)["services"]["trading_guardian"];print(d["status"],d["pid"],d["restart_count"],d["uptime_seconds"])'
echo "glog: $(wc -l < $G) dec10: $(grep -c '^2026-12-10' $G) positional: $(awk '/^2026-12-10 10:06:26/{f=1} f' $G | wc -l) errclass: $(awk '/^2026-12-10 10:06:26/{f=1} f' $G | grep -cE 'Traceback|Error|Exception|CRITICAL')"
echo "-- dec10 lines after 15:21:06 ET (ts + word3):"; awk '/^2026-12-10 15:21:06/{f=1;next} f && /^2026-12-10/{print $1,$2,$3}' $G
echo "== TRADING TURN after M (ts):"; aft | grep 'TRADING TURN' | grep -oE '^\[[^]]*\]'
echo "== MEMORY: current MiB $(( $(cat $cg/memory.current)/1048576 ))"; awk '$1=="anon"||$1=="file"||$1=="slab_reclaimable"{printf "%s %.2f GiB\n",$1,$2/1073741824}' $cg/memory.stat; tr '\n' ' ' < $cg/memory.events; echo; head -1 $cg/memory.pressure; echo "pids: $(cat $cg/pids.current)"
echo "-- survey2cad tree (rss etimes pcpu pid ppid comm argv0 nargs):"; for p in $(pgrep -f 'survey2cad|gia_draft'); do ps -o rss=,etimes=,pcpu=,pid=,ppid=,comm= -p $p 2>/dev/null | tr '\n' ' '; tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | awk 'NR==1{a=$0} END{printf " argv0=%s nargs=%d\n", a, NR-1}'; done
echo "pgrep survey2cad: $(pgrep -fc survey2cad) bakeoff: $(pgrep -fc bakeoff) preflight: $(pgrep -fc preflight) claude-p: $(pgrep -fc '^claude -p')"
echo "-- young>400MB (argv0 only):"; ps -eo rss=,etimes=,pid=,ppid=,comm= --sort=-rss | awk '$1>409600 && $2<2400' | while read r e p pp c; do echo "$r $e $p $pp $c $(tr '\0' ' ' < /proc/$p/cmdline 2>/dev/null | awk '{print $1}')"; done
echo "== ws per minute after M:"; aft | grep '\[ws\]' | grep -oE 'T2[01]:[0-9]{2}' | sort | uniq -c | tr '\n' ' '; echo; aft | grep '\[ws\]' | tail -3 | cut -c1-80
echo "node: $(grep VmRSS /proc/1401101/status) fds: $(ls /proc/1401101/fd | wc -l)"
echo "== 478729:"; python3 -c '
import json,os,time
d="/root/warren-gateway/jobs/cc_async_1796926478729"; j=json.load(open(d+"/job.json")); e=d+"/events.jsonl"; o=d+"/output.txt"
print("status",j.get("status"),"cost",j.get("cost"),"exit",j.get("exitCode"),"out",os.path.getsize(o) if os.path.exists(o) else None,"evage",int(time.time()-os.path.getmtime(e)) if os.path.exists(e) else None,"budget_warn",sum(1 for l in open(e) if "budget" in l.lower()) if os.path.exists(e) else None)'
echo "cc_logs dec10 files: $(ls $C | grep -Ec 'cc_async_1796(8[89]|9)') completions after M: $(aft | grep -cE 'diff review cc_async|Task cc_async_[0-9]+ delivered')"
echo "cpu10s:"; a=$(awk '/^usage_usec/{print $2}' $cg/cpu.stat); sleep 10; b=$(awk '/^usage_usec/{print $2}' $cg/cpu.stat); echo "$(( (b-a)/100000 ))%"
sleep 30; probe
echo "events: $(tr '\n' ' ' < $cg/memory.events) current MiB $(( $(cat $cg/memory.current)/1048576 ))"
sleep 40; probe
echo "== warren.log size $(stat -c %s $L) last: $(tail -1 $L | cut -c1-26)"
echo "FOLLOWUP DONE $(date -u +%T)"
