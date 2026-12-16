echo "== RECHECK525 $(date -u +%T)"
echo "-- memory: $(( $(cat /sys/fs/cgroup/memory.current) / 1048576 )) MiB | $(grep -E '^(max|oom|oom_kill) ' /sys/fs/cgroup/memory.events | tr '\n' ' ') | pids $(cat /sys/fs/cgroup/pids.current)"
echo "-- anon/file: $(awk '$1=="anon"{printf "anon=%.2fGiB ",$2/1073741824} $1=="file"{printf "file=%.2fGiB",$2/1073741824}' /sys/fs/cgroup/memory.stat)"
for i in 1 2 3; do curl -s -o /dev/null -w "local %{http_code} %{time_total}\n" -m 5 http://127.0.0.1:18789/health; done
curl -s -m 10 http://127.0.0.1:9999/status | python3 -c "
import sys,json
d=json.load(sys.stdin); s=d if isinstance(d,list) else d.get('services',d)
items=s if isinstance(s,list) else list(s.values())
base={'warren_drafter':(None,0),'trading_guardian':(1772654,0),'continuous_capture':(1772229,0),'db_live':(1772649,0),'cftunnel':(1771374,0),'fuse_watchdog':(1771572,0),'mediagen':(1772386,0),'go2rtc':(1772215,0),'wif_refresh':(1771410,0),'brain_network':(1771576,0)}
ch=[]
for it in items:
    n=it.get('name'); 
    if n in base:
        p,r=base[n]
        if it.get('pid')!=p or it.get('restart_count')!=r: ch.append((n,it.get('pid'),it.get('restart_count'),it.get('status')))
print('   /status', len(items), 'running', sum(1 for it in items if it.get('status')=='running'), '| changed:', ch or 'none')
w=[it for it in items if it.get('name')=='warren']; print('   warren now:', {k:w[0].get(k) for k in ('status','pid','restart_count','uptime_seconds','last_exit_code')} if w else 'MISSING')
" 2>&1 | head -3
echo "-- tree under 1650713 (pid ppid rssMB etimes comm nargs):"
for b in $(pgrep -P 1650713); do echo "  bash $b $(ps -o etimes= -p $b)"; for t in $(pgrep -P $b); do for g in $(pgrep -P $t); do echo "    gia_draft $g rss=$(( $(ps -o rss= -p $g) / 1024 ))MB et=$(ps -o etimes= -p $g)"; for w in $(pgrep -P $g); do echo "      worker $w rss=$(( $(ps -o rss= -p $w) / 1024 ))MB et=$(ps -o etimes= -p $w) nargs=$(tr '\0' '\n' < /proc/$w/cmdline 2>/dev/null | wc -l)"; for c in $(pgrep -P $w); do echo "        child $c rss=$(( $(ps -o rss= -p $c) / 1024 ))MB et=$(ps -o etimes= -p $c)"; done; done; done; done; done
echo "-- gone? 1637009 1637010 1618793 1618795 1642701 1645313:"; for p in 1637009 1637010 1618793 1618795 1642701 1645313; do [ -d /proc/$p ] && echo "  $p ALIVE $(ps -o rss=,etimes= -p $p)" || echo "  $p gone"; done
echo "-- ppid-1 python orphans (pid etimes rss comm):"; ps -eo pid,ppid,etimes,rss,comm | awk '$2==1 && $5 ~ /python/ && $1!=2912285 && $1!=1251469 && $1!=2458007'
echo "-- warren_drafter.log: $(wc -l < /root/supervisor/logs/warren_drafter.log) lines mtime $(stat -c %y /root/supervisor/logs/warren_drafter.log | cut -c1-19) | kill-ish $(tail -300 /root/supervisor/logs/warren_drafter.log | grep -ciE 'kill|oom|signal 9|-9')"
echo "-- supervisor.log after 22:13:40 excl flappers (new supervisor 22:13:21):"; awk '$0 > "[2026-12-15 22:13:40"' /root/supervisor/logs/supervisor.log | grep -vE 'homeassistant|vision|audio|speaker_verify|glasses_vlm|lab_rtsp|lab_arm_tunnel|\[warren\] (Health check|Stopped|Auto-restarting|Started)' | tail -5
echo "-- node (port owner): $(ps -o pid=,etimes=,rss= -p $(ss -ltnp 2>/dev/null | grep ":18789 " | grep -oE "pid=[0-9]+" | cut -d= -f2 | head -1))"
echo "-- last log: $(tail -1 /root/supervisor/logs/warren.log | cut -c1-90)"
echo "-- identity 00:00-01:59 Dec 16: $(grep -cE '^\[2026-12-16T(00|01):[0-5].*\[identity\] Loaded' /root/supervisor/logs/warren.log)"
echo "-- gaps>=60 since 00:00 Dec 16: $(grep -nE '^\[2026-12-16T0[0-3]' /root/supervisor/logs/warren.log | awk -F'[][]' '{split($2,a,"T"); t=a[2]; sub("Z","",t); split(t,h,":"); s=h[1]*3600+h[2]*60+h[3]; if (prev && s-prev>=60 && prevline ~ /run_command/) print substr(prevline,13,8), int(s-prev)"s"; prev=s; prevline=$0}' | awk '$1>="04:00"' | tr '\n' ';')"
echo "-- memory again: $(( $(cat /sys/fs/cgroup/memory.current) / 1048576 )) MiB | $(grep -E '^(max|oom_kill) ' /sys/fs/cgroup/memory.events | tr '\n' ' ')"
echo "== RECHECK525 DONE $(date -u +%T)"
