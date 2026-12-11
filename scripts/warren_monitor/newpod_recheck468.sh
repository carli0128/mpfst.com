L=/root/supervisor/logs/warren.log; G=/root/warren-gateway; cg=/sys/fs/cgroup; C=/root/warren-gateway/cc_logs; S=/root/supervisor/logs/supervisor.log; M="[2026-12-11T00:29"
aft() { awk -v m="$M" '$1 ~ /^\[2026/ && $1 > m' $L; }
echo "== RECHECK $(date -u +%T)"
echo "-- memory: current $(( $(cat $cg/memory.current)/1048576 )) MiB max $(( $(cat $cg/memory.max)/1048576 )) anon $(awk '/^anon /{printf "%.2f",$2/2^30}' $cg/memory.stat) file $(awk '/^file /{printf "%.2f",$2/2^30}' $cg/memory.stat) inactive_file $(awk '/^inactive_file /{printf "%.2f",$2/2^30}' $cg/memory.stat) active_file $(awk '/^active_file /{printf "%.2f",$2/2^30}' $cg/memory.stat) slab_rec $(awk '/^slab_reclaimable /{printf "%.2f",$2/2^30}' $cg/memory.stat) | events: $(tr '\n' ' ' < $cg/memory.events)| pids $(cat $cg/pids.current)"
echo "-- pressure: $(cat $cg/memory.pressure | tr '\n' ' ' | cut -c1-120)"
echo "-- rsync ancestry (pid comm etimes):"; for r in $(pgrep -x rsync); do p=$r; for i in 1 2 3 4 5 6 7 8; do echo "   $p $(ps -o comm=,etimes=,pcpu= -p $p 2>/dev/null)"; pp=$(ps -o ppid= -p $p 2>/dev/null | tr -d ' '); [ -z "$pp" ] || [ "$pp" -le 1 ] && break; p=$pp; done; echo "   fd mount prefixes: $(ls -l /proc/$r/fd 2>/dev/null | awk '{print $NF}' | sed -E 's|^(/[^/]+).*|\1|' | sort | uniq -c | tr '\n' ' ')| cwd prefix: $(readlink /proc/$r/cwd | cut -d/ -f1-2) | io: $(awk '/read_bytes|write_bytes/{printf "%s %d MiB; ",$1,$2/1048576}' /proc/$r/io 2>/dev/null)"; done
echo "-- mount: $(grep -c ' /workspace ' /proc/mounts) $(ls /workspace/gia-corpus 2>&1 | wc -l) entries env byte $(head -c 1 /workspace/.env | wc -c) | geesefs: $(ps -o rss=,etimes=,pcpu= -p $(pgrep -x geesefs | head -1) 2>/dev/null) | watchdog ALERT lines: $(grep -c ALERT /root/supervisor/logs/fuse_watchdog.log) last: $(grep ALERT /root/supervisor/logs/fuse_watchdog.log | tail -1 | cut -c1-19) | Transport today: $(grep -c '^\[2026-12-11.*Transport endpoint' $S)"
echo "-- supervised rc check:"; curl -s -m 5 localhost:9999/status | python3 -c "
import json,sys;s=json.load(sys.stdin)['services'];b={'warren':31,'warren_drafter':1,'trading_guardian':37,'db_live':3,'cftunnel':1,'fuse_watchdog':1,'mediagen':0,'go2rtc':1,'wif_refresh':0}
print('   total',len(s),'running',sum(1 for v in s.values() if v.get('status')=='running'),'| changed:',{k:(s[k]['restart_count'],s[k]['uptime_seconds']) for k in b if k in s and s[k]['restart_count']!=b[k]} or 'none','| glasses rc',s['glasses_vlm']['restart_count'],'| wif up',s['wif_refresh']['uptime_seconds'])"
echo "-- supervisor.log lines after 00:59:50 (ts + svc only):"; awk '$0 > "[2026-12-11 00:59:51"' $S | grep -vE '\[(glasses_vlm|speaker_verify|lab_rtsp|lab_arm_tunnel|continuous_capture|vision|audio|homeassistant)\]' | awk '{print "   ",$1,$2,$3,$4}' | tail -6
echo "-- local health x3:"; for i in 1 2 3; do curl -s -o /dev/null -w '  %{http_code} %{time_total}\n' -m 5 http://127.0.0.1:18789/health; done; echo "  backlog: $(ss -ltn 'sport = :18789' | awk 'NR>1{print $2}') | last log: $(tail -1 $L | cut -c1-45)"
echo "-- turns after 01:13 (ts + last cost/rounds):"; grep -E '^\[2026-12-11T01:[1-5].*(SSE Chat \[|\[cost\] SSE round)' $L | awk '/SSE Chat/{if(t)print "   "t" "c" "r; t=substr($1,2,19); c=0; r=0} /\[cost\]/{c=$NF; r=$5} END{if(t)print "   "t" "c" "r}'
echo "-- dec11 web turns + awk sum: $(grep '^\[2026-12-11' $L | grep -c 'SSE Chat \[') | $(grep '^\[2026-12-11' $L | grep -E 'SSE Chat \[|\[cost\] SSE round' | awk '/SSE Chat/{if(t)s+=c; t=1; c=0} /\[cost\]/{c=substr($NF,3)+0} END{s+=c; printf "%.2f",s}')"
echo "-- newest job (6th):"; python3 - <<'PY'
import json,os,time
J='/root/warren-gateway/jobs'; idx=json.load(open(J+'/index.json'))
ids=sorted([x.get('id','') for x in (idx if isinstance(idx,list) else idx.values()) if isinstance(x,dict)])[-7:]
for i in ids:
    d=J+'/'+i
    try:
        x=json.load(open(d+'/job.json'))
    except Exception as e: print('  ',i[-6:],'job.json',type(e).__name__); continue
    o=d+'/output.txt'; e=d+'/events.jsonl'
    ev=open(e).read() if os.path.exists(e) else ''
    print('  ',i[-6:],str(x.get('createdAt',''))[11:19],'dl',str(x.get('deadlineAt',''))[11:19],x.get('status'),'cost',x.get('cost'),'out',os.path.getsize(o) if os.path.exists(o) else 0,'| events mention: services.json',ev.count('services.json'),'wif',ev.lower().count('wif'),'warren_supervisor.py',ev.count('warren_supervisor.py'),'vendor_llm.py',ev.count('vendor_llm.py'),'rsync',ev.count('rsync'))
PY
echo "-- budgets: $(for p in $(pgrep -f '^claude -p'); do tr '\0' ' ' < /proc/$p/cmdline | grep -oE 'max-budget-usd [0-9]+' | awk '{printf "%s ",$2}'; done)| claude -p $(pgrep -fc '^claude -p')"
echo "-- wif_token.py location(s) (dir first 2 comps, mtime): $(find /root /workspace -maxdepth 3 -name 'wif_token.py' -printf '%TT %h\n' 2>/dev/null | cut -d/ -f1-3 | tr '\n' ';')"
echo "-- cc_logs/lab: $(ls /root/warren-gateway/cc_logs/lab 2>/dev/null | wc -l) files, mtime $(stat -c %y /root/warren-gateway/cc_logs/lab 2>/dev/null | cut -c1-19)"
echo "-- ws per minute after M (hhmm:count), part 1/2:"; aft | grep '\[ws\]' | cut -c13-17 | sort | uniq -c | awk 'NR<=30{printf "%s:%s ",$2,$1}'; echo; echo "   part 2/2:"; aft | grep '\[ws\]' | cut -c13-17 | sort | uniq -c | awk 'NR>30{printf "%s:%s ",$2,$1}'; echo
echo "-- ws peak minute lines (clients): $(aft | grep -oE '^\[[^]]*\] \[ws\] WebSocket connected \((2[5-9]|3[0-9]) clients\)' | head -3 | cut -c1-25,40- | tr '\n' ';')"
echo "-- freezes since 01:00 (>=15 s after run_command):"; grep -nE '^\[2026-12-11T01' $L | awk -F'[][]' '{ts=$2; split(ts,a,"T"); split(a[2],b,":"); s=b[1]*3600+b[2]*60+b[3]; if(prev && s-prev>=15 && prevline ~ /\[tool\] Executing: run_command/) printf "   %s gap %ds\n", substr(prevts,12,8), s-prev; prev=s; prevts=ts; prevline=$0}'
sleep 20; echo "-- memory +20s: current $(( $(cat $cg/memory.current)/1048576 )) MiB file $(awk '/^file /{printf "%.2f",$2/2^30}' $cg/memory.stat) | events: $(tr '\n' ' ' < $cg/memory.events)"
sleep 20; echo "-- memory +40s: current $(( $(cat $cg/memory.current)/1048576 )) MiB file $(awk '/^file /{printf "%.2f",$2/2^30}' $cg/memory.stat) | events: $(tr '\n' ' ' < $cg/memory.events) | rsync alive: $(pgrep -xc rsync)"
echo "== RECHECK DONE $(date -u +%T)"
