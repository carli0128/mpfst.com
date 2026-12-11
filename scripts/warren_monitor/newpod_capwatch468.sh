L=/root/supervisor/logs/warren.log; G=/root/warren-gateway; cg=/sys/fs/cgroup; C=/root/warren-gateway/cc_logs; M="[2026-12-11T00:29"; R="[2026-12-09T10:59"; S=/root/supervisor/logs/supervisor.log
aft() { awk -v m="$M" '$1 ~ /^\[2026/ && $1 > m' $L; }
echo "== FU468 $(date -u +%T)"
echo "-- hour 00 FINAL / hour 01 Round/Running: $(grep '^\[2026-12-11T00' $L | grep -c '\[heartbeat\].*Round')/$(grep '^\[2026-12-11T00' $L | grep -c '\[heartbeat\] Running') | $(grep '^\[2026-12-11T01' $L | grep -c '\[heartbeat\].*Round')/$(grep '^\[2026-12-11T01' $L | grep -c '\[heartbeat\] Running')"
echo "-- WIF_REFRESH (new service 00:59:50):"
curl -s -m 5 localhost:9999/status | python3 -c "
import json,sys;d=json.load(sys.stdin);s=d['services'];print('  /status total',len(s),'running',sum(1 for v in s.values() if v.get('status')=='running'));w=s.get('wif_refresh');print('  wif_refresh:',{k:w.get(k) for k in ('status','pid','port','uptime_seconds','restart_count','last_exit_code','priority')} if w else 'ABSENT')"
P=$(ls /root/supervisor/services.json 2>/dev/null || find /root/supervisor /root/warren-gateway -maxdepth 2 -name services.json 2>/dev/null | head -1); echo "  services.json path: $P $(stat -c '%y %s' $P | cut -c1-19,36-)"
python3 - "$P" <<'PY'
import json,os,sys
p=sys.argv[1]; d=json.load(open(p)); items=d.get('services',d) if isinstance(d,dict) else d
if isinstance(items,dict): e=items.get('wif_refresh'); n=len(items)
else:
    n=len(items); e=next((x for x in items if x.get('name')=='wif_refresh'),None)
print('  entries',n)
if e:
    print('  wif_refresh keys:',sorted(e.keys()))
    c=e.get('cmd') or e.get('command') or e.get('args') or ''
    c=c if isinstance(c,str) else ' '.join(map(str,c))
    w=c.split(); print('  cmd argv0:',os.path.basename(w[0]) if w else '?','argv1:',os.path.basename(w[1]) if len(w)>1 else '-','nargs',len(w),'| cwd:',os.path.basename(str(e.get('cwd',''))) or '-','| env keys:',sorted((e.get('env') or {}).keys()) if isinstance(e.get('env'),dict) else '-')
else: print('  wif_refresh NOT in file')
PY
for p in 2656886; do echo "  pid $(ps -o rss=,etimes=,pid=,ppid=,comm= -p $p 2>/dev/null) argv0=$(basename "$(tr '\0' ' ' < /proc/$p/cmdline 2>/dev/null | awk '{print $1}')" 2>/dev/null) argv1=$(basename "$(tr '\0' ' ' < /proc/$p/cmdline 2>/dev/null | awk '{print $2}')" 2>/dev/null) nargs=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | wc -l) children=$(pgrep -P $p | wc -l)"; done
echo "  supervisor.log wif lines: $(grep -c wif_refresh $S) first: $(grep wif_refresh $S | head -1 | cut -c1-21) last: $(grep wif_refresh $S | tail -1 | cut -c1-21) | 'Config reloaded' today: $(grep -c '^\[2026-12-11.*Config reloaded' $S) all-log: $(grep -c 'Config reloaded' $S) last: $(grep 'Config reloaded' $S | tail -1 | cut -c1-21)"
echo "  wif log: $(ls -la --time-style=+%T /root/supervisor/logs/ | grep -i wif | awk '{print $5,$6,$7}' | tr '\n' ' ') lines $(cat /root/supervisor/logs/wif_refresh.log 2>/dev/null | wc -l) last-ts: $(tail -1 /root/supervisor/logs/wif_refresh.log 2>/dev/null | cut -c1-19)"
echo "  warren.log wif_refresh mentions: $(grep -c wif_refresh $L) first: $(grep wif_refresh $L | head -1 | cut -c1-25) last: $(grep wif_refresh $L | tail -1 | cut -c1-25) | 'wif' any: $(grep -ci 'wif' $L)"
echo "  tool calls 00:58:27-01:00:30 (ts tool only):"; aft | awk '$1>"[2026-12-11T00:58:27" && $1<"[2026-12-11T01:00:30"' | grep 'Executing:' | awk '{split($4,a,"("); print "   ",$1,a[1]}'
echo "  run_command lines 00:59 naming services.json/wif_refresh/reload/9999 (count): $(grep -E '^\[2026-12-11T00:59' $L | grep 'Executing: run_command' | grep -ciE 'services.json|wif_refresh|reload|:9999')"
echo "  write_file 00:5x-01:0x naming services.json (count): $(grep -E '^\[2026-12-11T(00:5|01:0)' $L | grep 'Executing: write_file' | grep -ci 'services.json') | any tool today naming wif: $(grep '^\[2026-12-11' $L | grep 'Executing:' | grep -ci wif) | run_command today naming services.json: $(grep '^\[2026-12-11' $L | grep 'Executing: run_command' | grep -ci 'services.json') | naming reload: $(grep '^\[2026-12-11' $L | grep 'Executing: run_command' | grep -ci 'reload')"
echo "  files under /root/supervisor modified today (basename mtime):"; find /root/supervisor -maxdepth 1 -type f -newermt '2026-12-11 00:00:00' -printf '    %TT %f\n' 2>/dev/null | cut -c1-60 | head -8
echo "  new files in /root/warren-gateway/tools or /root/tools today:"; find /root/warren-gateway/tools /root/tools -maxdepth 1 -type f -newermt '2026-12-11 00:00:00' -printf '    %TT %f\n' 2>/dev/null | sed -E 's/[0-9]{3,}/<n>/g' | head -8
echo "  rc/uptime of baseline services:"; curl -s -m 5 localhost:9999/status | python3 -c "
import json,sys;s=json.load(sys.stdin)['services'];b={'warren':31,'warren_drafter':1,'trading_guardian':37,'db_live':3,'cftunnel':1,'fuse_watchdog':1,'mediagen':0,'go2rtc':1,'relay':None,'embedding_server':None,'autobackup':None}
print('    changed:',{k:(s[k]['restart_count'],s[k]['uptime_seconds']) for k in b if k in s and b[k] is not None and s[k]['restart_count']!=b[k]} or 'none');print('    rc/up:',{k:(s[k].get('restart_count'),s[k].get('uptime_seconds')) for k in b if k in s})"
echo "-- jobs 384067 / 817227 (selected keys):"; for j in 1796945384067 1796948817227; do python3 - "$j" <<'PY'
import json,os,sys
j=sys.argv[1]; d='/root/warren-gateway/jobs/cc_async_'+j
keys=['status','cost','exitCode','deadlineAt','finishedAt','createdAt','code','signal','endedAt','verdict','score']
for f in ['job.json','exit.json','review.json']:
    p=os.path.join(d,f)
    if os.path.exists(p):
        try:
            x=json.load(open(p)); print('  ',j[-6:],f,{k:x.get(k) for k in keys if k in x})
        except Exception as e: print('  ',j[-6:],f,'parse-error',type(e).__name__)
    else: print('  ',j[-6:],f,'missing')
o=os.path.join(d,'output.txt'); e=os.path.join(d,'events.jsonl')
print('  ',j[-6:],'output bytes',os.path.getsize(o) if os.path.exists(o) else 'none','events lines',sum(1 for _ in open(e)) if os.path.exists(e) else 'none')
PY
done
echo "-- running jobs (id created dl status cost out evage):"; for j in 1796949552126 1796949594442 1796950341214 1796951731894 1796951799724; do python3 -c "
import json,os,time;d='/root/warren-gateway/jobs/cc_async_$j';x=json.load(open(d+'/job.json'));o=d+'/output.txt';e=d+'/events.jsonl';print('  ${j: -6}',str(x.get('createdAt',''))[11:19],'dl',str(x.get('deadlineAt',''))[11:19],x.get('status'),'cost',x.get('cost'),'out',os.path.getsize(o) if os.path.exists(o) else 0,'evage',int(time.time()-os.path.getmtime(e)) if os.path.exists(e) else '-','evlines',sum(1 for _ in open(e)) if os.path.exists(e) else '-')"; done
echo "-- referent/dispatch lines after M:"; aft | grep -E '\[referent\]|referent checker' | cut -c1-100
echo "-- claude -p: $(pgrep -fc '^claude -p') job_wrap: $(pgrep -fc job_wrap.sh) budgets: $(for p in $(pgrep -f '^claude -p'); do tr '\0' ' ' < /proc/$p/cmdline | grep -oE 'max-budget-usd [0-9]+' | awk '{printf "%s ",$2}'; done)| started detached $(grep -c 'started detached' $L) dispatched $(grep -c 'claude_code dispatched' $L) index $(python3 -c "import json;print(len(json.load(open('$G/jobs/index.json'))))")"
echo "-- REFUSALS after M: incall $(aft | grep -c 'in-call refusal fallback') fable $(aft | grep -c 'Fable refusal') double $(aft | grep -c 'vendor failover (double-refusal)') answered $(aft | grep -c '✅ vendor failover') | socket hang up all-log $(grep -c 'socket hang up' $L) dec11 $(grep '^\[2026-12-11' $L | grep -c 'socket hang up') | Thinking block all-log $(grep -c 'Thinking block error' $L) after M $(aft | grep -c 'Thinking block error')"
echo "-- ad-hoc non-200 since R (cut 60):"; awk -v m="$R" '$1 ~ /^\[2026/ && $1 > m' $L | grep -E '[45][0-9][0-9].*[Aa]nthropic' | cut -c1-60
echo "-- the 00:56:38 turn (ts + 3 fields):"; aft | awk '$1>"[2026-12-11T00:56:38" && $1<"[2026-12-11T00:56:50"' | awk '{print "   ",$1,$2,$3,$4}' | head -12
echo "-- 00:58 turn cache lines (every 3rd):"; aft | awk '$1>"[2026-12-11T00:58:27" && $1<"[2026-12-11T01:12:10"' | grep -oE '^\[[^]]*\] \[cache\] SSE [A-Z]+: [0-9]+ cached, [0-9]+ written, [0-9]+ uncached' | awk 'NR%3==1' | head -12
echo "-- 00:58 turn tool histogram:"; aft | awk '$1>"[2026-12-11T00:58:27" && $1<"[2026-12-11T01:12:10"' | grep -oE 'Executing: [a-z_]+' | sort | uniq -c | sort -rn | head -8 | tr '\n' ';'; echo
echo "-- 00:58 turn images/attachments: $(aft | awk '$1>"[2026-12-11T00:58:27" && $1<"[2026-12-11T01:12:10"' | grep -ciE 'attachment|image/|analyze_image')"
echo "-- cost rounds 01:09-01:12 + tools (safe fields):"; aft | awk '$1>"[2026-12-11T01:08:50" && $1<"[2026-12-11T01:11:30"' | grep -oE '^\[[^]]*\] \[cost\] SSE round [0-9]+: ~\$[0-9.]+|^\[[^]]*\] \[tool\] Executing: [a-z_]+|^\[[^]]*\] \[notify\] Task cc_async_[0-9]+' | head -14
echo "-- ws per minute after M (hhmm:count):"; aft | grep '\[ws\]' | cut -c13-17 | sort | uniq -c | awk '{printf "%s:%s ",$2,$1}'; echo
echo "  last ws: $(grep '\[ws\]' $L | tail -1 | cut -c1-80) | max clients after M: $(aft | grep -oE 'connected \([0-9]+ clients\)' | grep -oE '[0-9]+' | sort -n | tail -1)"
echo "-- survey2cad/bakeoff matches (rss etimes pid ppid comm | argv0 nargs | parent comm):"
for p in $(pgrep -f 'survey2cad|gia_draft|run_revise|bakeoff|preflight'); do a=$(tr '\0' ' ' < /proc/$p/cmdline 2>/dev/null | awk '{print $1}'); n=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | wc -l); pp=$(ps -o ppid= -p $p 2>/dev/null | tr -d ' '); echo "  $(ps -o rss=,etimes=,pid=,ppid=,comm= -p $p 2>/dev/null) | $(basename "$a" 2>/dev/null) nargs=$n | parent $(ps -o comm= -p $pp 2>/dev/null)"; done
echo "-- orphans (ppid 1: grep/find/timeout):"; for p in $(pgrep -P 1 -x grep; pgrep -P 1 -x find; pgrep -P 1 -x timeout); do echo "  $(ps -o rss=,etimes=,pid=,comm= -p $p 2>/dev/null) nargs=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | wc -l)"; done
echo "-- 2615950 alive: $([ -d /proc/2615950 ] && echo yes || echo no) start: $(ps -o lstart= -p 2615950 2>/dev/null)"
echo "-- rsync procs (rss etimes pid ppid comm | parent comm / grandparent comm | nargs):"; for p in $(pgrep -x rsync); do pp=$(ps -o ppid= -p $p | tr -d ' '); gp=$(ps -o ppid= -p $pp 2>/dev/null | tr -d ' '); echo "  $(ps -o rss=,etimes=,pid=,ppid=,comm= -p $p) | $(ps -o comm= -p $pp 2>/dev/null) / $(ps -o comm= -p ${gp:-1} 2>/dev/null) | nargs $(tr '\0' '\n' < /proc/$p/cmdline | wc -l)"; done
echo "-- python3 tools/ procs (rss etimes pcpu pid ppid comm | argv1 basename masked nargs | parent comm):"; for p in $(pgrep -f 'python3 tools/'); do a=$(tr '\0' ' ' < /proc/$p/cmdline 2>/dev/null | awk '{print $2}'); pp=$(ps -o ppid= -p $p 2>/dev/null | tr -d ' '); echo "  $(ps -o rss=,etimes=,pcpu=,pid=,ppid=,comm= -p $p 2>/dev/null) | $(basename "$a" | sed -E 's/[0-9]{3,}/<n>/g') nargs=$(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | wc -l) | parent $(ps -o comm= -p $pp 2>/dev/null)"; done
echo "-- top cpu 5 (pcpu pid comm argv1-basename-masked):"; ps -eo pcpu=,pid=,comm=,args= --sort=-pcpu | head -5 | awk '{printf "  %s %s %s %s\n",$1,$2,$3,$5}' | sed -E 's/[0-9]{3,}/<n>/g; s|/[^ ]*/||g'
echo "-- memory: current $(( $(cat $cg/memory.current)/1048576 )) MiB anon $(awk '/^anon /{printf "%.2f",$2/2^30}' $cg/memory.stat) file $(awk '/^file /{printf "%.2f",$2/2^30}' $cg/memory.stat) inactive_file $(awk '/^inactive_file /{printf "%.2f",$2/2^30}' $cg/memory.stat) slab_rec $(awk '/^slab_reclaimable /{printf "%.2f",$2/2^30}' $cg/memory.stat) | events: $(tr '\n' ' ' < $cg/memory.events)| pids $(cat $cg/pids.current) | pressure $(head -1 $cg/memory.pressure | cut -c1-30)"
echo "-- cannot fork: warren.log $(grep -ciE 'cannot fork|EAGAIN' $L) last: $(grep -iE 'cannot fork|EAGAIN' $L | tail -1 | cut -c1-25) | supervisor.log $(grep -ciE 'cannot fork|EAGAIN' $S) last: $(grep -iE 'cannot fork|EAGAIN' $S | tail -1 | cut -c1-21)"
echo "-- guardian: $(curl -s -m 5 localhost:9999/status | python3 -c "import json,sys;s=json.load(sys.stdin)['services']['trading_guardian'];print(s['status'],s['pid'],'rc',s['restart_count'],'up',s['uptime_seconds'])") | glog $(wc -l < /root/supervisor/logs/trading_guardian.log) last $(tail -1 /root/supervisor/logs/trading_guardian.log | awk '{print $1,$2,$3}') | positional $(awk '/^2026-12-10 10:06:26/{f=1} f' /root/supervisor/logs/trading_guardian.log | wc -l)/$(awk '/^2026-12-10 10:06:26/{f=1} f' /root/supervisor/logs/trading_guardian.log | grep -cE 'Traceback|Error|Exception|CRITICAL')"
echo "-- env: $(stat -c '%y %s' /workspace/.env | cut -c1-23,36-) lines $(wc -l < /workspace/.env) line10 sha $(sed -n '10p' /workspace/.env | sha256sum | cut -c1-10) proc sha $(tr '\0' '\n' < /proc/1401101/environ | grep '^ANTHROPIC_API_KEY=' | sha256sum | cut -c1-10)"
echo "-- go2rtc fds $(ls /proc/1931922/fd | wc -l) | node rss $(grep VmRSS /proc/1401101/status | awk '{print $2}') kB fds $(ls /proc/1401101/fd | wc -l) | mirror errs $(grep -c 'mirror error' /root/supervisor/logs/fuse_watchdog.log) lines $(wc -l < /root/supervisor/logs/fuse_watchdog.log) | hb log $(stat -c '%s %y' $G/heartbeat_log.jsonl | cut -c1-27) lines $(wc -l < $G/heartbeat_log.jsonl)"
echo "-- cc_logs: dec11-mtime files $(find $C -maxdepth 1 -type f -newermt '2026-12-11 00:00:00' | wc -l) total $(ls $C | wc -l) | strict credit files $(grep -il 'credit balance is too low' $C/* | wc -l)"
echo "-- notify after M by level: $(aft | grep -oE '\[notify\] \[(warning|info|critical)\]' | sort | uniq -c | tr '\n' ' ')"
echo "-- local health x3:"; for i in 1 2 3; do curl -s -o /dev/null -w '  %{http_code} %{time_total}\n' -m 5 http://127.0.0.1:18789/health; done; echo "  backlog: $(ss -ltn 'sport = :18789' | awk 'NR>1{print $2}')"
echo "-- last log line: $(tail -1 $L | cut -c1-60)"
a=$(awk '/usage_usec/{print $2}' $cg/cpu.stat); sleep 10; b=$(awk '/usage_usec/{print $2}' $cg/cpu.stat); echo "-- cgroup cpu 10s: $(( (b-a)/100000 ))%"
echo "-- memory again: current $(( $(cat $cg/memory.current)/1048576 )) MiB | events: $(tr '\n' ' ' < $cg/memory.events)"
echo "== FU468 DONE $(date -u +%T)"
