echo "== MOUNTOUT520 $(date -u +%T)"
echo "-- mount now:"; findmnt -no SOURCE,TARGET,FSTYPE,OPTIONS /workspace | cut -c1-120; echo "corpus entries: $(ls /workspace/gia-corpus 2>/dev/null | wc -l) env byte: $(head -c1 /workspace/.env 2>/dev/null | wc -c)"
echo "-- fuse_watchdog.log lines since 13:00 ET today:"; grep -E '^2026-12-15 1[3-9]:' /root/supervisor/logs/fuse_watchdog.log | cut -c1-160
echo "-- watchdog ALERT total: $(grep -c ALERT /root/supervisor/logs/fuse_watchdog.log) lines: $(wc -l < /root/supervisor/logs/fuse_watchdog.log)"
echo "-- supervisor.log 22:14-23:59 (flappers excluded; the new supervisor started 22:13:21):"; grep -E '^\[2026-12-15 (22:(1[4-9]|[2-5][0-9])|23:)' /root/supervisor/logs/supervisor.log | grep -vE 'homeassistant|\[vision\]|\[audio\]|speaker_verify|glasses_vlm|lab_rtsp|lab_arm|Auto-restarting|Failed to start' | cut -c1-150
echo "-- warren Started lines since 22:13 (expect x1): Started x$(grep -E '^\[2026-12-15 (22:(1[3-9]|[2-5][0-9])|23:)' /root/supervisor/logs/supervisor.log | grep -c '\[warren\] Started') | last: $(grep -E '^\[2026-12-15 (22:(1[3-9]|[2-5][0-9])|23:)' /root/supervisor/logs/supervisor.log | grep '\[warren\]' | tail -1 | cut -c1-90)"
echo "-- Transport endpoint lines today: $(grep '^\[2026-12-15' /root/supervisor/logs/supervisor.log | grep -c 'Transport endpoint') | after 18:21:18: $(grep '^\[2026-12-15' /root/supervisor/logs/supervisor.log | grep 'Transport endpoint' | awk '$2>"18:21:18"' | wc -l) | first/last after: $(grep '^\[2026-12-15' /root/supervisor/logs/supervisor.log | grep 'Transport endpoint' | awk '$2>"18:21:18"{print $2}' | sed -n '1p;$p' | tr '\n' ' ')"
echo "-- warren.log 18:15-18:22 (identity/notify/cost/cache filtered):"; grep -E '^\[2026-12-15T18:(1[5-9]|2[0-2])' /root/supervisor/logs/warren.log | awk '$1>"[2026-12-15T18:15:00"' | grep -vE '\[identity\]|\[notify\]|\[cost\]|\[cache|\[control\] (STT|Transcribe)|\[voice\]' | sed -E 's/(Executing: [a-z_]+).*/\1/; s/(\[liveact\] tick error: Command failed: python3 )\S+/\1<path omitted>/' | cut -c1-140 | head -14
echo "-- warren.log ENOTCONN/EIO/Transport today: $(grep '^\[2026-12-15' /root/supervisor/logs/warren.log | grep -cE 'ENOTCONN|EIO|Transport endpoint')"
echo "-- /status key services:"; curl -s -m 5 http://127.0.0.1:9999/status | python3 -c "
import sys,json; d=json.load(sys.stdin); s=d.get('services',d)
items=s if isinstance(s,list) else [{**v,'name':k} for k,v in s.items()]
for x in items:
  if x.get('name') in ('warren','warren_drafter','trading_guardian','continuous_capture','db_live','cftunnel','fuse_watchdog','wif_refresh','brain_network','mediagen','go2rtc'): print('  ',x.get('name'),x.get('status'),x.get('pid'),'rc',x.get('restart_count'),'up',x.get('uptime_seconds'),'lec',x.get('last_exit_code'))
print('  total',len(items),'running',sum(1 for x in items if x.get('status')=='running'))"
echo "-- 7796 owner: $(ss -ltnp 2>/dev/null | grep ':7796 ' | grep -oE 'pid=[0-9]+' | head -1)"
echo "-- db_live.log tail 6 (fields 1-4):"; tail -6 /root/supervisor/logs/db_live.log | awk '{print $1,$2,$3,$4}' | cut -c1-100
echo "-- guardian.log since 13:15 ET (fields 1-3):"; grep -E '^2026-12-15 13:(1[5-9]|[2-5][0-9])|^2026-12-15 1[4-9]:' /workspace/trading/public_daily/logs/guardian.log 2>/dev/null | awk '{print $1,$2,$3}' | head -10; echo "glog lines: $(wc -l < /workspace/trading/public_daily/logs/guardian.log 2>/dev/null)"
echo "-- continuous_capture log tail 2 (cut 100):"; tail -2 /root/supervisor/logs/continuous_capture.log 2>/dev/null | cut -c1-100
echo "-- drafter/survey2cad procs now (pid ppid rssMB etimes comm nargs):"; for p in $(pgrep -f 'survey2cad|gia_draft|run_tests|drafter_intake' 2>/dev/null); do [ -r /proc/$p/cmdline ] || continue; n=$(tr '\0' '\n' < /proc/$p/cmdline | wc -l); printf "  %s %s %sMB %ss %s nargs=%s\n" "$p" "$(ps -o ppid= -p $p | tr -d ' ')" "$(( $(ps -o rss= -p $p | tr -d ' ') / 1024 ))" "$(ps -o etimes= -p $p | tr -d ' ')" "$(ps -o comm= -p $p)" "$n"; done | grep -v pgrep | head -12
echo "-- warren_drafter.log tail: lines $(wc -l < /root/supervisor/logs/warren_drafter.log 2>/dev/null) mtime $(stat -c %y /root/supervisor/logs/warren_drafter.log 2>/dev/null | cut -c12-19) | lines 18:2x: $(grep -cE '^\[?2026-12-15[T ]18:2' /root/supervisor/logs/warren_drafter.log 2>/dev/null)"
echo "-- ppid-1 orphans young<4h (pid etimes comm):"; ps -eo pid=,ppid=,etimes=,comm= | awk '$2==1 && $3<14400 && $4!~/^(cloudflared|python3)$/ {print "  "$1,$3,$4}' | head -8
echo "-- CC job: $(python3 -c "import json;d=json.load(open('/root/warren-gateway/jobs/cc_async_1797357213334/job.json'));print(d.get('status'),'hb',d.get('heartbeatAt') or d.get('lastHeartbeat'),'dl',d.get('deadline') or d.get('deadlineAt'))" 2>/dev/null) | claude -p alive: $(pgrep -fc 'claude -p')"
echo "-- local x3:"; for i in 1 2 3; do curl -s -o /dev/null -w '  %{http_code} %{time_total}\n' -m 6 http://127.0.0.1:18789/health; sleep 1; done
echo "-- memory: $(( $(cat /sys/fs/cgroup/memory.current) / 1048576 )) MiB | $(tr '\n' ' ' < /sys/fs/cgroup/memory.events) | pids $(cat /sys/fs/cgroup/pids.current)"
echo "-- last log line: $(tail -1 /root/supervisor/logs/warren.log | cut -c1-90)"
echo "== MOUNTOUT520 DONE $(date -u +%T)"
