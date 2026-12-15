echo "== MOUNTOUT497 $(date -u +%T)"
echo "-- mount now:"; grep ' /workspace ' /proc/mounts | cut -c1-100; ls /workspace/gia-corpus >/dev/null 2>&1 && echo "gia-corpus ls OK" || echo "gia-corpus ls FAIL"; echo "env mtime $(stat -c '%y' /workspace/.env 2>&1 | cut -c1-19)"
echo "-- geesefs procs (pid etimes comm):"; ps -eo pid,etimes,comm,args | grep -E '[g]eesefs' | awk '{print $1,$2,$3}' | head -5
F=$(ls /root/warren-gateway/tools/fuse_watchdog.log /root/supervisor/logs/fuse_watchdog.log 2>/dev/null | head -1); echo "-- watchdog log: $F lines $(wc -l < "$F")"
echo "-- watchdog lines since 23:30 ET (cut 140):"; awk '$1" "$2 >= "2026-12-14 23:30:00"' "$F" | cut -c1-140 | head -40
echo "-- supervisor.log 04:38-04:45 excl flappers (cut 110):"; grep -E '^\[2026-12-15 04:(3[89]|4[0-5])' /root/supervisor/logs/supervisor.log | grep -vE 'homeassistant|\[vision\]|\[audio\]|speaker_verify|glasses_vlm|lab_rtsp|lab_arm_tunnel' | cut -c1-110 | head -60
echo "-- supervisor Transport lines today: $(grep '^\[2026-12-15' /root/supervisor/logs/supervisor.log | grep -c 'Transport endpoint') first/last:"; grep '^\[2026-12-15' /root/supervisor/logs/supervisor.log | grep 'Transport endpoint' | sed -n '1p;$p' | cut -c1-110
echo "-- supervisor [warren] lines today: $(grep '^\[2026-12-15' /root/supervisor/logs/supervisor.log | grep -c '\[warren\]')"
echo "-- /status restart counts vs 496 baseline:"; curl -s -m 10 http://127.0.0.1:9999/status | python3 -c "
import sys,json
d=json.load(sys.stdin); s=d if isinstance(d,list) else d.get('services',d); it=s if isinstance(s,list) else list(s.values())
base={'warren':38,'warren_drafter':7,'trading_guardian':42,'continuous_capture':33574,'db_live':3,'cftunnel':1,'fuse_watchdog':1,'mediagen':0,'go2rtc':1,'wif_refresh':0,'brain_network':0,'lab_vision':2,'relay':1,'scheduler':1,'scanner':1,'lattice':1,'intake_web':1,'lab_assistant':1,'embedding_server':0,'chroma':0,'autobackup':0,'coherence':0,'eufy':0,'eufyws':0,'flowroute':0,'marketdata':0,'options_scanner':0}
n=0
for x in it:
  nm=x.get('name'); rc=x.get('restart_count')
  if nm in base:
    n+=1
    if rc!=base[nm]: print('CHANGED',nm,'rc',base[nm],'->',rc,'pid',x.get('pid'),'up',x.get('uptime_seconds'),'lec',x.get('last_exit_code'))
print('checked',n,'of',len(base),'| total',len(it),'running',sum(1 for x in it if x.get('status')=='running'))
"
echo "-- warren.log 04:38-04:42 non-routine (cut 120):"; grep -E '^\[2026-12-15T04:(3[89]|4[0-2])' /root/supervisor/logs/warren.log | grep -vE 'heartbeat\] (Running|\[)|\[cost\]|\[cache\]|\[tool\] Executing|\[office\]|\[refresh\] Brain|\[spatial\]|\[identity\] MEMORY|\[cam' | cut -c1-120 | head -30
echo "-- warren.log Transport/ENOTCONN/EIO today: $(grep '^\[2026-12-15' /root/supervisor/logs/warren.log | grep -cE 'Transport endpoint|ENOTCONN|EIO')"
echo "-- drafter pids alive?"; ps -o pid,etimes,rss,comm -p 95920,95922,1145772,1145774,1166657,1167848,1092405 2>/dev/null
D=/root/supervisor/logs/warren_drafter.log; echo "-- warren_drafter.log: lines $(wc -l < $D) mtime $(stat -c %y $D | cut -c1-19) | lines since 04:30: $(grep -cE '^(\[)?2026-12-15[ T]04:[3-5]' $D) | kill/error-ish since 04:30: $(grep -E '^(\[)?2026-12-15[ T]04:[3-5]' $D | grep -ciE 'kill|error|fail|Transport|exit')"
echo "-- children of 95922:"; ps -o pid,ppid,etimes,rss,comm --ppid 95922
echo "-- gia_draft/survey2cad/fake procs now (pid ppid etimes rss comm):"; ps -eo pid,ppid,etimes,rss,comm,args | grep -E '[g]ia_draft|[s]urvey2cad|[f]ake_gia|[r]un_tests' | awk '{print $1,$2,$3,$4,$5}' | head
echo "-- CC job children (pid ppid etimes comm):"; ps -eo pid,ppid,etimes,comm | awk '$2==1182586 || $2==1182580'
echo "-- memory: $(( $(cat /sys/fs/cgroup/memory.current)/1048576 )) MiB | $(grep -E 'max|oom' /sys/fs/cgroup/memory.events | tr '\n' ' ')"
echo "-- key services now:"; curl -s -m 10 http://127.0.0.1:9999/status | python3 -c "
import sys,json
d=json.load(sys.stdin); s=d if isinstance(d,list) else d.get('services',d); it=s if isinstance(s,list) else list(s.values())
[print(x.get('name'),x.get('status'),x.get('pid'),'rc',x.get('restart_count'),'up',x.get('uptime_seconds'),'lec',x.get('last_exit_code')) for x in it if x.get('name') in ('db_live','trading_guardian','continuous_capture','fuse_watchdog','warren','warren_drafter','brain_network','wif_refresh','go2rtc','cftunnel','lab_vision','relay','mediagen','scheduler','scanner','lattice','intake_web','lab_assistant')]
"
echo "-- local health x3:"; for i in 1 2 3; do curl -s -o /dev/null -w 'local %{http_code} %{time_total}\n' -m 5 http://127.0.0.1:18789/health; done
echo "-- node pid: $(pgrep -f 'node warren_gateway.mjs' | head -1) | cloudflared: $(pgrep -c -x cloudflared)"
echo "== MOUNTOUT497 DONE $(date -u +%T)"
