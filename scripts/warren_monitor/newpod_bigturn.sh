L=/root/supervisor/logs/warren.log
G=/root/warren-gateway
echo "== $(date -u +%H:%M:%S) cost lines for the 09:53-10:03 turn:"
grep -E '^\[2026-12-07T(09:5[3-9]|10:0[0-3])' $L | grep '\[cost\]' | cut -c1-120
echo "== tool names used in that turn (counts):"
grep -E '^\[2026-12-07T(09:5[3-9]|10:0[0-3])' $L | grep '\[tool\] Executing:' | sed -E 's/.*Executing: ([a-z_]+)\(.*/\1/' | sort | uniq -c | sort -rn | head -12
echo "== attachment / image / document / pdf indicator lines in that turn (filtered, 120 chars):"
grep -E '^\[2026-12-07T(09:5[3-9]|10:0[0-3])' $L | grep -iE 'attach|image|document|pdf|vision|media|\[cache|\[thinking\]|tokens' | grep -viE 'sk-ant|token error|\[tool\] Executing' | cut -c1-120 | head -15
echo "== non-routine lines 08:52-10:16 (filtered, 150 chars, max 30):"
awk '/^\[2026-12-07T(08:5[2-9]|09:|10:0|10:1[0-6])/' $L | grep -vE 'sk-ant|ASC_|EPERM|copyFileSync|ModuleJob|ModuleLoader|asyncRunEntry|archive_memory|MEMORY archive failed|\[identity\]|Coherence sweep|Worldview refreshed|Live brain digest|Brain context refreshed|\[heartbeat\]|\[tool\] (Executing|Truncating)|\[notify\] SSE client|\[office\]|\[field\]|\[ws\]|\[cost\]|\[cache|\[thinking\]|\[refresh\]|\[digest\]|\[gate\]|\[context\]|\[liveact\]|\[apns\]|\[skills\]|\[bootstrap\]|\[startup\]|\[vantage-pulse\]|\[voice\] Context push|\[session\]|\[control\] SSE Chat|\[primer\]|^\s*$' | cut -c1-150 | head -30
echo "== untimestamped CC dispatch lines today (all, 130 chars):"
grep -nE '^\[CC\] claude_code dispatched|^\[cc_async\] cc_async_[0-9]+ started' $L | awk -F: '$1 > 0' | tail -12 | cut -d: -f2- | cut -c1-130
echo "== /root/public lines + preceding tool call (tool name only):"
grep -n "can't cd to /root/public" $L | cut -d: -f1 | while read n; do sed -n "$((n-3)),$((n-1))p" $L | grep '\[tool\] Executing' | tail -1 | sed -E 's/\(.*//' | cut -c1-90; done; ls -ld /root/public /workspace/public 2>&1 | cut -c1-100
echo "== jobs/index.json: today's jobs (whitelisted keys only):"
python3 - <<'PY'
import json,re
try:
    d=json.load(open('/root/warren-gateway/jobs/index.json'))
except Exception as e:
    print('index load failed',e); d=None
if d is not None:
    jobs = d if isinstance(d,list) else (d.get('jobs') or list(d.values()))
    if isinstance(jobs,dict): jobs=list(jobs.values())
    ok=re.compile(r'^(id|jobId|status|state|budget|budgetUsd|cost|costUsd|totalCost|usd|started|startedAt|ended|endedAt|finished|finishedAt|exit|exitCode|deadline|deadlineMin|autoResume|resumed|resumes|cancel|cancelled|cancelReason|channel|durationMs)$',re.I)
    n=0
    for j in jobs:
        if not isinstance(j,dict): continue
        jid=str(j.get('id') or j.get('jobId') or '')
        if '17966' not in jid and '17965' not in jid: continue
        n+=1
        print({k:(v if not isinstance(v,str) else v[:40]) for k,v in j.items() if ok.match(k)})
    print('today-ish jobs:',n,'| total:',len(jobs))
PY
echo "== MEMORY.md location/size/mtime:"
find $G -maxdepth 2 -name 'MEMORY.md' -printf '%s %TY-%Tm-%Td %TH:%TM %p\n' 2>/dev/null; ls -la /workspace/MEMORY.md 2>/dev/null | awk '{print $5,$6,$7,$8,$9}'
echo "== camera claim: heartbeat_log entries mentioning camera daemon / 7796 (first, last, count):"
grep -iE 'camera daemon|capture-daemon|7796' $G/heartbeat_log.jsonl | grep -oE '"timestamp":"[^"]+"' | sed -n '1p;$p'; grep -ciE 'camera daemon|capture-daemon|7796' $G/heartbeat_log.jsonl
echo "== 7796 health + lab_vision/eufy log tails (120 chars):"
curl -s -m 5 -o /dev/null -w "7796 health %{http_code} %{time_total}s\n" http://127.0.0.1:7796/health
ls /root/supervisor/logs | grep -iE 'eufy|rtsp|vision|capture|snap' | tr '\n' ' '; echo
for f in lab_vision eufy eufyws rtsp_keepalive lab_snap_rtsp; do [ -f /root/supervisor/logs/$f.log ] && { echo "-- $f.log:"; tail -2 /root/supervisor/logs/$f.log | cut -c1-120; }; done
echo "== BIGTURN DONE"
