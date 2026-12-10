L=/root/supervisor/logs/warren.log; G=/root/supervisor/logs/trading_guardian.log; cg=/sys/fs/cgroup; C=/root/warren-gateway/cc_logs; J=/root/warren-gateway/jobs; M="[2026-12-10T21:00"
aft() { awk -v m="$M" '$1 ~ /^\[2026/ && $1 > m' $L; }
probe() { echo "-- probe $(date -u +%T)"; for i in 1 2 3 4; do curl -s -o /dev/null -m 5 -w 'local %{http_code} %{time_total}\n' http://127.0.0.1:18789/health; done; echo "backlog $(ss -ltn | awk '$4 ~ /:18789$/ {print $2}')"; echo "last: $(tail -1 $L | cut -c1-90)"; }
echo "== F464 $(date -u +%T)"
probe
echo "== ENV"
stat -c '%y %s' /workspace/.env; echo "lines: $(wc -l < /workspace/.env) comment/blank: $(grep -cE '^\s*(#|$)' /workspace/.env)"
echo "names now: $(grep -oE '^[A-Za-z_][A-Za-z0-9_]*=' /workspace/.env | tr -d = | sort | tr '\n' ' ')"
B=$(find /workspace/warren-backups/warren-backup-20261210 -maxdepth 3 -name '.env' -type f 2>/dev/null | head -1); echo "backup env: $B $(stat -c '%y %s' "$B" 2>/dev/null)"
if [ -n "$B" ]; then echo "-- name diff (backup vs now):"; diff <(grep -oE '^[A-Za-z_][A-Za-z0-9_]*=' "$B" | tr -d = | sort) <(grep -oE '^[A-Za-z_][A-Za-z0-9_]*=' /workspace/.env | tr -d = | sort); echo "-- value-changed names:"; for n in $(grep -oE '^[A-Za-z_][A-Za-z0-9_]*=' /workspace/.env | tr -d = | sort -u); do a=$(grep -E "^$n=" "$B" | sha256sum | cut -c1-8); b=$(grep -E "^$n=" /workspace/.env | sha256sum | cut -c1-8); [ "$a" != "$b" ] && echo "  $n changed"; done; echo "-- end"; fi
echo "env-mentioning tool/log lines 21:2x-21:4x (count only): $(aft | grep -E '^\[2026-12-10T21:[2-4]' | grep -c '\.env')"
echo "run_command lines mentioning .env 21:2x-21:4x (count): $(aft | grep -E '^\[2026-12-10T21:[2-4]' | grep 'Executing: run_command' | grep -c '\.env')"
echo "== REFUSALS after M"
echo "in-call refusal: $(aft | grep -c 'in-call refusal fallback') fable refusal: $(aft | grep -c 'Fable refusal') double-refusal: $(aft | grep -c 'vendor failover (double-refusal)') answered: $(aft | grep -c '✅ vendor failover') diag-sse: $(aft | grep -c '\[diag-sse\]') all-log double-refusal: $(grep -c 'vendor failover (double-refusal) →' $L)"
echo "== GUARDIAN"
curl -s http://127.0.0.1:9999/status | python3 -c 'import json,sys; d=json.load(sys.stdin)["services"]["trading_guardian"]; print(d["status"],d["pid"],d["restart_count"],d["uptime_seconds"])'
echo "glog: $(wc -l < $G) dec10: $(grep -c '^2026-12-10' $G) positional: $(awk '/^2026-12-10 10:06:26/{f=1} f' $G | wc -l) errclass: $(awk '/^2026-12-10 10:06:26/{f=1} f' $G | grep -cE 'Traceback|Error|Exception|CRITICAL')"
awk '/^2026-12-10 15:56:34/{f=1;next} f && /^2026-12-10/{print $1,$2,$3}' $G
S=/workspace/trading/public_daily/guardian_state.json; echo "state: $(stat -c '%y %s' $S)"; python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print("keys:", len(d), sorted(d.keys())[:12] if isinstance(d,dict) else type(d).__name__)' $S 2>&1 | cut -c1-160
echo "turns dir: $(ls -1 /workspace/trading/public_daily/turns 2>/dev/null | wc -l) entries, newest $(ls -lt --time-style=+%T /workspace/trading/public_daily/turns 2>/dev/null | awk 'NR==2{print $6}')"
ls -la --time-style=+%T /workspace/trading/public_daily | grep -E ' (guardian.py|entitlements.json|ledger.jsonl)$' | awk '{print $5,$6,$7}'
echo "== HEARTBEAT"
echo "hour 21: Round $(grep '^\[2026-12-10T21' $L | grep -c '\[heartbeat\].*Round') Running $(grep '^\[2026-12-10T21' $L | grep -c '\[heartbeat\] Running')"
echo "gcm caps dec10: $(grep '^\[2026-12-10T' $L | grep -c 'gia_corpus_monitor\] Max rounds') gia_ops caps: $(grep '^\[2026-12-10T' $L | grep -c 'gia_ops\] Max rounds') hb Error: $(grep -c '\[heartbeat\] Error' $L)"
echo "-- gcm 21:39 run"; aft | grep -E '^\[2026-12-10T21:(39|4[0-9]|5[0-9])' | grep -E 'gia_corpus_monitor|Error \[' | sed -E 's/(Round [0-9]+: [0-9]+ tool call\(s\)).*/\1/' | cut -c1-110
echo "-- FREEZES since 21:40"
grep -nE '^\[2026-12-10T' $L | python3 -c '
import sys,re
prev=None;pt=None;pl=""
for line in sys.stdin:
    m=re.match(r"\d+:\[2026-12-10T(\d\d):(\d\d):(\d\d)",line)
    if not m: continue
    t=int(m.group(1))*3600+int(m.group(2))*60+int(m.group(3)); ts=m.group(1)+":"+m.group(2)+":"+m.group(3)
    if prev is not None and pt>="21:40:00":
        gap=t-prev
        if gap>=15 and "[tool] Executing: run_command" in pl: print(pt,"gap",str(gap)+"s")
    prev=t;pt=ts;pl=line
'
echo "== MEMORY"
echo "current MiB: $(( $(cat $cg/memory.current)/1048576 ))"; awk '/^(anon|file|slab_reclaimable) /{printf "%s %.2f GiB\n",$1,$2/1073741824}' $cg/memory.stat; echo "events: $(cat $cg/memory.events | tr '\n' ' ')"; echo "pressure: $(head -1 $cg/memory.pressure)"; echo "pids: $(cat $cg/pids.current)"
echo "-- survey2cad/gia_draft/run_revise/bakeoff tree (rss etimes pcpu pid ppid comm argv0 nargs)"
for p in $(pgrep -f 'survey2cad|gia_draft|run_revise|bakeoff'); do a0=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | head -1); n=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | wc -l); ps -o rss=,etimes=,pcpu=,pid=,ppid=,comm= -p $p 2>/dev/null | tr -s ' ' | sed "s|\$| $a0 nargs=$n|"; done
echo "pgrep survey2cad: $(pgrep -fc survey2cad) bakeoff: $(pgrep -fc bakeoff) run_revise: $(pgrep -fc run_revise) claude-p: $(pgrep -fc '^claude -p')"
echo "-- young>400MB (argv0 only)"; ps -eo rss=,etimes=,pid=,ppid= --sort=-rss | awk '$1>409600 && $2<7200' | while read r e p pp; do echo "$p $pp $r $e $(tr '\0' ' ' < /proc/$p/cmdline 2>/dev/null | awk '{print $1}')"; done
echo "== WS per minute 21:00-"; aft | grep '\[ws\]' | grep -oE '^\[2026-12-10T21:[0-9]{2}' | sort | uniq -c | awk '{printf "%s:%s ",substr($2,16,2),$1}'; echo
aft | grep '\[ws\]' | tail -3 | cut -c1-80
echo "node: $(grep VmRSS /proc/1401101/status) fds $(ls /proc/1401101/fd | wc -l)"
echo "== 478729"; python3 -c 'import json,os,time; j=json.load(open("/root/warren-gateway/jobs/cc_async_1796926478729/job.json")); print(j.get("status"),j.get("cost"),j.get("exitCode"),j.get("finishedAt"),j.get("deadlineAt")); o="/root/warren-gateway/jobs/cc_async_1796926478729/output.txt"; e="/root/warren-gateway/jobs/cc_async_1796926478729/events.jsonl"; print("out",os.path.getsize(o) if os.path.exists(o) else None,"evage",int(time.time()-os.path.getmtime(e)) if os.path.exists(e) else None); print("budget_warning", sum(1 for l in open(e) if "budget" in l) if os.path.exists(e) else None)'
echo "cc_logs dec10: $(ls $C | grep -cE 'cc_async_1796(8[89]|9)') completions after M: $(aft | grep -cE 'diff review cc_async|Task cc_async_[0-9]+ delivered')"
echo "-- chat turns after 21:44"; aft | grep -E '^\[2026-12-10T21:(4[4-9]|5)' | grep -E 'SSE Chat \[|\[cost\] SSE round' | grep -oE '^\[[^]]*\] \[cost\] SSE round [0-9]+: ~\$[0-9.]+|^\[[^]]*\] \[control\] SSE Chat \[[^]]*\]' | tail -6 | cut -c1-70
echo "-- cpu 10s"; a=$(awk '/^usage_usec/{print $2}' $cg/cpu.stat); sleep 10; b=$(awk '/^usage_usec/{print $2}' $cg/cpu.stat); echo "$(( (b-a)/100000 ))%"
sleep 20; probe
echo "events: $(cat $cg/memory.events | tr '\n' ' ')"; echo "current MiB: $(( $(cat $cg/memory.current)/1048576 ))"
sleep 30; probe
echo "warren.log: $(stat -c %s $L) last $(tail -1 $L | cut -c1-30)"
echo "== F464 DONE $(date -u +%T)"
