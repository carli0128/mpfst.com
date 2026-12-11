L=/root/supervisor/logs/warren.log; C=/root/warren-gateway/cc_logs; M="[2026-12-11T06:20"; G=/root/supervisor/logs/trading_guardian.log; S=/root/supervisor/logs/supervisor.log; W=/root/supervisor/logs/fuse_watchdog.log; J=/root/warren-gateway/jobs; cg=/sys/fs/cgroup
aft() { awk -v m="$M" '$1 ~ /^\[2026/ && $1 > m' $L; }
echo "== MOUNT $(date -u +%T)"; grep ' /workspace ' /proc/mounts | cut -c1-70; echo "corpus entries: $(ls /workspace/gia-corpus | wc -l) env byte: $(head -c 1 /workspace/.env | wc -c)"
echo "== WATCHDOG"; echo "ALERT after 19:00 ET Dec9: $(awk '$1" "$2 >= "2026-12-09 19:00:00"' $W | grep -cE 'ALERT|probe fail')"; echo "mirror err total: $(grep -c 'mirror error' $W) code24: $(grep -c 'code 24' $W) last: $(grep 'mirror error' $W | tail -1 | cut -c1-19) mtime: $(stat -c '%y' $W | cut -c12-19) lines: $(wc -l < $W)"
echo "== TRANSPORT dec11: $(grep '^\[2026-12-11' $S | grep -c 'Transport endpoint') last: $(grep '^\[2026-12-11' $S | grep 'Transport endpoint' | tail -1 | cut -c1-21)"
echo "== GUARDIAN"; curl -s localhost:9999/status | python3 -c 'import sys,json; d=json.load(sys.stdin); s=d["services"]["trading_guardian"]; print({k:s.get(k) for k in ("status","pid","restart_count","uptime_seconds","last_exit_code")})'
ps -o pid,ppid,etimes,comm -p 2357655,2357656 2>/dev/null
echo "glog lines: $(wc -l < $G) last: $(tail -1 $G | awk '{print $1,$2}') dec11 lines: $(grep -c '^2026-12-11' $G)"; grep '^2026-12-11' $G | awk '{print $1,$2,$3}' | tail -4
echo "positional post-restart: $(awk '/^2026-12-10 10:06:26/{f=1} f' $G | wc -l) errclass: $(awk '/^2026-12-10 10:06:26/{f=1} f' $G | grep -cE 'Traceback|Error|Exception|CRITICAL')"; awk '/^2026-12-10 10:06:26/{f=1} f' $G | grep -E 'Traceback|Error|Exception|CRITICAL' | cut -c1-70
ls -la --time-style=+%T /workspace/trading/public_daily | grep -E ' (guardian_state.json|guardian.py|entitlements.json|ledger.jsonl)$' | awk '{print $5,$6,$7}'
ls -ld --time-style=+%T /workspace/trading/public_daily/tests /workspace/trading/public_daily/__pycache__ | awk '{print $6,$7}'
echo "== BACKUP"; ls -1t /workspace/warren-backups | head -8 | tr '\n' ' '; echo; for f in /root/supervisor/logs/autobackup.log /root/warren-gateway/logs/autobackup.log /workspace/warren-backups/autobackup.log /var/log/autobackup.log; do [ -f $f ] && { tail -1 $f | cut -c1-120; break; }; done
echo "== MEMORY"; echo "current MiB: $(( $(cat $cg/memory.current) / 1048576 ))"; awk '$1 ~ /^(anon|file|active_file|inactive_file|slab_reclaimable|slab_unreclaimable)$/ {printf "%s %.2f GiB\n", $1, $2/1073741824}' $cg/memory.stat
echo "events: $(cat $cg/memory.events | tr '\n' ' ')"; sleep 20; echo "events+20s: $(cat $cg/memory.events | tr '\n' ' ')"
echo "peak GiB: $(( $(cat $cg/memory.peak) / 1073741824 )) pressure: $(grep -E '^(some|full)' $cg/memory.pressure | awk '{print $1, $2}' | tr '\n' ' ')"
ps -eo rss,etimes,pid,ppid,comm --sort=-rss | awk 'NR==1 || $1>307200'
echo "-- young>400MB"; ps -eo pid,ppid,rss,etimes,args --sort=-rss | awk 'NR>1 && $3>409600 && $4<7200 {print $1,$2,$3,$4,$5,$6}' | python3 -c '
import sys,os
for l in sys.stdin:
    p=l.split()
    print(*(p[:4]+[os.path.basename(x) for x in p[4:6]]))
'
echo "node RSS: $(grep VmRSS /proc/1401101/status | awk '{print $2,$3}') fds: $(ls /proc/1401101/fd | wc -l)"
echo "-- supervisor after 00:35"; awk '$1" "$2 > "[2026-12-10 00:35:00]"' $S | grep -vE '\[(glasses_vlm|speaker_verify|lab_rtsp|lab_arm_tunnel|continuous_capture|vision|audio|homeassistant)\]' | cut -c1-120 | tail -8
echo "-- go2rtc fds: $(ls /proc/1931922/fd | wc -l) rss: $(grep VmRSS /proc/1931922/status | awk '{print $2,$3}') closewait: $(ss -tanp 2>/dev/null | grep CLOSE-WAIT | grep -c go2rtc)"
df -h / | tail -1
echo "== CREDIT"; echo "(1) strict files: $(grep -il 'credit balance is too low' $C/* 2>/dev/null | wc -l)"; echo "(2) strict after M: $(aft | grep -i 'credit' | grep -vE '\[tool\] Executing|\[consciousness\]|\[notify\]|\[apns\]|\[task-engine\]|\[initiative\]|\[heartbeat\] NOTIFY' | wc -l)"; echo "(3) newer files: $(find $C -newermt '2026-12-08 21:54:30' -type f 2>/dev/null | xargs -r grep -il 'credit balance is too low' 2>/dev/null | wc -l)"
ls -la --time-style=+%T $C | grep -E 'cc_async_1796(8[89]|9)' | awk '{print $6,$5,$7}'
echo "markers newer than M: $(find $C -newermt '2026-12-11 06:20:00' -type f 2>/dev/null | xargs -r grep -ilE 'credit|insufficient|billing' 2>/dev/null | wc -l)"
echo "== PIDS $(cat $cg/pids.current)/$(cat $cg/pids.max) EAGAIN today: $(grep '^\[2026-12-11' $L | grep -c EAGAIN) cannot fork: $(grep -c 'Cannot fork' $L)"
echo "survey2cad: $(pgrep -fc survey2cad) bakeoff: $(pgrep -fc run_agent.py) preflight: $(pgrep -fc preflight)"
echo "== CC JOBS"; python3 - <<'PY'
import json,os,time
J="/root/warren-gateway/jobs"
idx=json.load(open(J+"/index.json"))
items = idx if isinstance(idx,list) else (idx.get("jobs") if isinstance(idx,dict) and isinstance(idx.get("jobs"),list) else list(idx.values()))
print("index entries:", len(items))
tot=0.0; n=0; running=[]; now=time.time()
for e in items:
    if not isinstance(e,dict): continue
    jid = str(e.get("id") or e.get("jobId") or "")
    created = str(e.get("createdAt",""))
    if not created.startswith("2026-12-11"): continue
    d = J+"/"+jid if os.path.isdir(J+"/"+jid) else J+"/cc_async_"+jid
    try: jj=json.load(open(d+"/job.json"))
    except Exception: jj={}
    st=jj.get("status",e.get("status")); cost=jj.get("cost"); err=jj.get("error") or ""
    ecl='timeout' if 'timed out' in str(err) else ('cancel' if err else '')
    out=d+"/output.txt"; osz=os.path.getsize(out) if os.path.exists(out) else 0
    ev=d+"/events.jsonl"; evage=int(now-os.path.getmtime(ev)) if os.path.exists(ev) else None
    rv=''
    try:
        r=json.load(open(d+"/review.json")); rv=f"rv={r.get('verdict')}/{r.get('score')}/{len(r.get('files',[]) or [])}f"
    except Exception: pass
    ex=''
    try:
        x=json.load(open(d+"/exit.json")); ex=f"exit={x.get('code')} sig={x.get('signal')} end={str(x.get('endedAt',''))[11:19]}"
    except Exception: pass
    short=jid[-6:]
    print(short, created[11:19], "dl", str(jj.get("deadlineAt",""))[11:19], st, "fin", str(jj.get("finishedAt",""))[11:19], "cost", cost, ecl, "out", osz, "evage", evage, rv, ex)
    if isinstance(cost,(int,float)): tot+=cost; n+=1
    if st in ("running","started","queued"): running.append(short)
print(f"SUM cost {tot:.2f} over {n} finished; running {running}")
PY
echo "claude -p: $(pgrep -fc '^claude -p') job_wrap: $(pgrep -fc job_wrap.sh)"; for p in $(pgrep -f '^claude -p'); do echo "pid $p rss $(grep VmRSS /proc/$p/status | awk '{print $2}') kB $(tr '\0' ' ' < /proc/$p/cmdline | grep -oE 'max-budget-usd [0-9.]+')"; done
echo "started detached: $(grep -c 'started detached' $L) CC dispatched: $(grep -c '\[CC\] claude_code dispatched' $L) completions after M: $(aft | grep -cE 'diff review cc_async|Task cc_async_[0-9]+ delivered')"
echo "-- job lines after M"; aft | grep -E 'cc_async|\[CC\]|\[notify\] Task|diff review|deadline|budget|resume' | cut -c1-140 | tail -12
echo "-- last 5 untimestamped"; grep -E '^\[(cc_async|CC)\]' $L | tail -5 | cut -c1-140
echo "pid_headroom: $(grep -c pid_headroom $L) job_wrap.sh: $(stat -c '%s %y' /root/warren-gateway/tools/job_wrap.sh | cut -c1-30)"
H=$(find /root/warren-gateway -maxdepth 3 -name heartbeat_log.jsonl 2>/dev/null | head -1); echo "hb log: $H $(stat -c '%s %y' $H 2>/dev/null | cut -c1-30) lines $(wc -l < $H 2>/dev/null)"
echo "A DONE $(date -u +%T)"
