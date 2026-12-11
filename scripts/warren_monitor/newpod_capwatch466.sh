L=/root/supervisor/logs/warren.log; G=/root/supervisor/logs/trading_guardian.log; cg=/sys/fs/cgroup; C=/root/warren-gateway/cc_logs; J=/root/warren-gateway/jobs
M="[2026-12-10T22:30"
aft() { awk -v m="$M" '$1 ~ /^\[2026/ && $1 > m' $L; }
probe() { echo "-- probe $(date -u +%T)"; for i in 1 2 3; do curl -s -o /dev/null -w 'local %{http_code} %{time_total}s\n' -m 5 http://127.0.0.1:18789/health; done; echo "backlog: $(ss -ltn 2>/dev/null | awk '$4 ~ /:18789$/ {print $2}')"; echo "last: $(tail -1 $L | cut -c1-90)"; }
probe
echo "== HEARTBEAT per hour"; for h in 21 22 23; do echo "hour $h: Round $(grep "^\[2026-12-10T$h" $L | grep -c '\[heartbeat\].*Round') Running $(grep "^\[2026-12-10T$h" $L | grep -c '\[heartbeat\] Running')"; done
echo "gcm Max dec10: $(grep '^\[2026-12-10T' $L | grep -c 'gia_corpus_monitor\] Max rounds')  gia_ops caps: $(grep '^\[2026-12-10T' $L | grep -c 'gia_ops\] Max rounds')  Error total: $(grep -c '\[heartbeat\] Error' $L)"
echo "-- heartbeat 22:30-23:00 tasks"; grep -E '^\[2026-12-10T22:(3|4|5)' $L | grep -E '\[heartbeat\] \[[a-z_]+\] (Running|Round|Max rounds)|\[heartbeat\] Running|\[heartbeat\] Error' | grep -v NOTIFY | sed -E 's/(Round [0-9]+: [0-9]+ tool call\(s\)).*/\1/' | cut -c1-110
echo "== REFUSALS after M: incall $(aft | grep -c 'in-call refusal fallback') fable $(aft | grep -c 'Fable refusal') double $(aft | grep -c 'vendor failover (double-refusal)') ok $(aft | grep -c '✅ vendor failover') diag $(aft | grep -c '\[diag-sse\]')"
echo "== OUTCOME lines after M: $(aft | grep -c '\[outcome\] ')  notify after M: $(aft | grep -c '\[notify\] \[')  referent after M: $(aft | grep -c '\[referent\]')"
echo "== 22:53 turn run_command count: $(awk '$1>="[2026-12-10T22:53:53" && $1<"[2026-12-10T23:01:00"' $L | grep -c 'Executing: run_command')  22:37 turn: $(awk '$1>="[2026-12-10T22:37:02" && $1<"[2026-12-10T22:43:00"' $L | grep -c 'Executing: run_command')  23:25 turn: $(awk '$1>="[2026-12-10T23:25:04" && $1<"[2026-12-10T23:31:00"' $L | grep -c 'Executing: run_command')"
echo "== FREEZES since 23:00 (>=15s after run_command)"; grep -nE '^\[2026-12-10T' $L | awk -F'[][]' '{ts=substr($2,12,8); split(ts,a,":"); s=a[1]*3600+a[2]*60+a[3]; if(prev!="" && s-prev>=15 && ts>="23:00:00" && pl ~ /\[tool\] Executing: run_command/) print pts" gap "(s-prev)"s"; prev=s; pts=ts; pl=$0}'
echo "== MEMORY $(date -u +%T)"; echo "current MiB: $(( $(cat $cg/memory.current)/1048576 ))"; grep -E '^(anon|file|inactive_file|active_file|slab_reclaimable) ' $cg/memory.stat | awk '{printf "%s %.2f GiB\n",$1,$2/1073741824}'; echo "events: $(tr '\n' ' ' < $cg/memory.events)"; echo "pressure: $(head -1 $cg/memory.pressure | cut -c1-40)"; echo "pids: $(cat $cg/pids.current)"
echo "-- tree"; for p in $(pgrep -f 'survey2cad|gia_draft|run_revise|bakeoff' | sort -u); do r=$(ps -o rss=,etimes=,pcpu=,pid=,ppid=,comm= -p $p 2>/dev/null); [ -n "$r" ] && { a0=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | head -1); n=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | wc -l); echo "$r $a0 nargs=$n"; }; done
echo "pgrep: survey2cad $(pgrep -fc survey2cad) bakeoff $(pgrep -fc bakeoff) run_revise $(pgrep -fc run_revise) claude-p $(pgrep -fc '^claude -p') job_wrap $(pgrep -fc job_wrap.sh)"
echo "-- start of 4th child"; ps -o lstart=,etimes= -p 2597068 2>/dev/null
echo "== WS per minute (last 15)"; grep '^\[2026-12-10T' $L | grep '\[ws\]' | cut -c2-17 | uniq -c | tail -15 | awk '{printf "%s:%s\n",substr($2,12,5),$1}'; echo "-- ws clients last 6"; grep '\[ws\]' $L | tail -6 | cut -c1-80; echo "node: $(grep VmRSS /proc/1401101/status) fds $(ls /proc/1401101/fd | wc -l)"
echo "== CC"; for j in 1796945384067 1796941445755; do python3 - "$J/cc_async_$j/job.json" <<'PY'
import json,sys,os,time
p=sys.argv[1]; d=json.load(open(p)); jd=os.path.dirname(p)
o=os.path.join(jd,'output.txt'); e=os.path.join(jd,'events.jsonl')
print(os.path.basename(jd)[-6:], d.get('status'), 'cost',d.get('cost'), 'exit',d.get('exitCode'), 'fin',(d.get('finishedAt') or '')[11:19], 'dl',(d.get('deadlineAt') or '')[11:19], 'out',os.path.getsize(o) if os.path.exists(o) else '-', 'evage',int(time.time()-os.path.getmtime(e)) if os.path.exists(e) else '-')
PY
done; echo "cc_logs dec10 files: $(ls $C | grep -cE 'cc_async_1796(8[89]|9)')"
echo "== GUARDIAN"; curl -s http://127.0.0.1:9999/status | python3 -c 'import json,sys; d=json.load(sys.stdin)["services"]["trading_guardian"]; print(d["status"],d["pid"],d["restart_count"],d["uptime_seconds"])'; echo "glog $(wc -l < $G) dec10 $(grep -c '^2026-12-10' $G) positional $(awk '/^2026-12-10 10:06:26/{f=1} f' $G | wc -l)"; ls -la --time-style=+%T /workspace/trading/public_daily | grep -E ' (guardian_state.json|guardian.py|entitlements.json|ledger.jsonl)$' | awk '{print $5,$6,$7}'
echo "== MIRROR"; W=/root/supervisor/logs/fuse_watchdog.log; echo "total $(grep -c 'mirror error' $W) code24 $(grep -c 'code 24' $W) last: $(grep 'mirror error' $W | tail -1 | cut -c1-19) lines $(wc -l < $W)"; grep -c 'ALERT' $W
echo "== CPU 10s"; a=$(awk '/usage_usec/{print $2}' $cg/cpu.stat); sleep 10; b=$(awk '/usage_usec/{print $2}' $cg/cpu.stat); echo "cgroup cpu: $(( (b-a)/100000 ))%"
echo "-- cost tail"; aft | grep -E '\[cost\] SSE round|SSE Chat \[' | grep -oE '^\[[^]]*\] \[cost\] SSE round [0-9]+: ~\$[0-9.]+|^\[[^]]*\] \[control\] SSE Chat \[[^]]*\]' | cut -c1-70 | tail -4
echo "-- 22:34 turn rounds: $(awk '$1>="[2026-12-10T22:34:15" && $1<"[2026-12-10T22:37:02"' $L | grep -c '\[cost\] SSE round')"
probe; echo "events: $(tr '\n' ' ' < $cg/memory.events)"; sleep 25; probe; echo "warren.log: $(stat -c %s $L) last $(tail -1 $L | cut -c2-20)"
