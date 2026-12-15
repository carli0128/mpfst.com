#!/bin/bash
echo "== MOUNTOUT505 $(date -u +%T)"
echo "-- mount now:"; findmnt -no SOURCE,TARGET,FSTYPE,OPTIONS /workspace | cut -c1-120; echo "corpus entries: $(ls /workspace/gia-corpus 2>/dev/null | wc -l) env byte: $(head -c1 /workspace/.env 2>/dev/null | wc -c)"
echo "-- geesefs: count $(pgrep -c geesefs) $(pgrep geesefs | head -1 | xargs -r ps -o pid=,etimes= -p)"
echo "-- fuse_watchdog.log lines since 06:00 ET today:"; grep -E '^2026-12-15 (0[6-9]|1[0-9]):' /root/supervisor/logs/fuse_watchdog.log | cut -c1-160
echo "-- watchdog ALERT lines today after 06:00 ET: $(grep -E '^2026-12-15 (0[6-9]|1[0-9]):' /root/supervisor/logs/fuse_watchdog.log | grep -c ALERT)"
echo "-- supervisor.log 11:03-11:14 (flappers excluded):"; grep -E '^\[2026-12-15 11:(0[3-9]|1[0-4])' /root/supervisor/logs/supervisor.log | grep -vE 'homeassistant|\[vision\]|\[audio\]|speaker_verify|glasses_vlm|lab_rtsp|lab_arm_tunnel' | cut -c1-150
echo "-- Transport endpoint lines today: $(grep '^\[2026-12-15' /root/supervisor/logs/supervisor.log | grep -c 'Transport endpoint') | after 04:40:26: $(grep '^\[2026-12-15' /root/supervisor/logs/supervisor.log | grep 'Transport endpoint' | awk -F'[][]' '{print $2}' | awk '$2>"04:40:26"' | wc -l) | first/last after 04:40:26:"; grep '^\[2026-12-15' /root/supervisor/logs/supervisor.log | grep 'Transport endpoint' | awk -F'[][]' '$2>"2026-12-15 04:40:26"' | sed -n '1p;$p' | cut -c1-120
echo "-- warren.log 11:03-11:07 (identity/notify filtered):"; grep -E '^\[2026-12-15T11:0[3-7]' /root/supervisor/logs/warren.log | grep -vE '\[identity\]|\[notify\]|\[control\] (STT|Transcribe)' | cut -c1-150
echo "-- warren.log ENOTCONN/EIO/Transport today: $(grep '^\[2026-12-15' /root/supervisor/logs/warren.log | grep -cE 'ENOTCONN|EIO|Transport endpoint')"
echo "-- /status vs 11:07 baseline (pid,rc):"
curl -s -m 10 http://127.0.0.1:9999/status | python3 -c '
import sys,json
d=json.load(sys.stdin)
svcs=d if isinstance(d,list) else d.get("services",d)
if isinstance(svcs,dict): svcs=[dict(v,name=k) if isinstance(v,dict) and "name" not in v else v for k,v in svcs.items()]
base={"warren":(727385,38),"warren_drafter":(95920,7),"trading_guardian":(1419223,50),"continuous_capture":(1419264,33586),"db_live":(1444984,3),"cftunnel":(369484,1),"fuse_watchdog":(2392766,1),"mediagen":(3006453,0),"go2rtc":(1931921,1),"wif_refresh":(2656886,0),"brain_network":(45853,0),"lab_vision":(2934195,2)}
ch=[]
for s in svcs:
  n=s.get("name")
  if n in base:
    print("  %-20s pid=%s rc=%s up=%s" % (n,s.get("pid"),s.get("restart_count"),s.get("uptime_seconds")))
    if (s.get("pid"),s.get("restart_count"))!=base[n]: ch.append(n)
print("changed vs 11:07 baseline:", ch or "none")
'
echo "-- drafter tree under 95922:"
for c in $(pgrep -P 95922); do echo "  bash $c et=$(ps -o etimes= -p $c | tr -d ' ')"; for t in $(pgrep -P $c); do for g in $(pgrep -P $t); do printf "    gia_draft %s rss=%sMB et=%s\n" $g $(( $(ps -o rss= -p $g 2>/dev/null || echo 0) / 1024 )) "$(ps -o etimes= -p $g | tr -d ' ')"; for w in $(pgrep -P $g); do printf "      worker %s rss=%sMB et=%s nargs=%s\n" $w $(( $(ps -o rss= -p $w 2>/dev/null || echo 0) / 1024 )) "$(ps -o etimes= -p $w | tr -d ' ')" "$(tr '\0' '\n' < /proc/$w/cmdline 2>/dev/null | wc -l)"; for k in $(pgrep -P $w); do printf "        child %s rss=%sMB et=%s\n" $k $(( $(ps -o rss= -p $k 2>/dev/null || echo 0) / 1024 )) "$(ps -o etimes= -p $k | tr -d ' ')"; done; done; done; done; done
echo "-- gone? old parents/workers:"; for p in 1258713 1258715 1259001 1259003 1259143 1259145 1409019 1411447 1410788 1412371 1409116 1408081 1380411; do [ -d /proc/$p ] && echo "  $p ALIVE $(ps -o etimes=,comm= -p $p)" || echo "  $p gone"; done
echo "-- drafter log: $(wc -l < /root/supervisor/logs/warren_drafter.log) lines mtime $(stat -c %y /root/supervisor/logs/warren_drafter.log | cut -c1-19) kill-ish $(grep -ciE 'kill|oom|died|signal' /root/supervisor/logs/warren_drafter.log)"
echo "-- db_live.log tail 4:"; tail -4 /root/supervisor/logs/db_live.log | cut -c1-110
echo "-- guardian.log since 06:04 ET (fields 1-3):"; grep -E '^2026-12-15 06:0[4-9]' /workspace/trading/public_daily/logs/guardian.log 2>/dev/null | awk '{print $1,$2,$3}' | head -8
echo "-- orphans/cloudflared/wif/brain alive:"; for p in 2912285 1251469 369485 2458007 2656886 45853 95920 95922 727386; do [ -d /proc/$p ] && echo "  $p alive" || echo "  $p GONE"; done
echo "-- local x3:"; for i in 1 2 3; do curl -s -o /dev/null -w 'local %{http_code} %{time_total}\n' -m 5 http://127.0.0.1:18789/health; done
echo "-- memory: $(( $(cat /sys/fs/cgroup/memory.current) / 1048576 )) MiB | $(tr '\n' ' ' < /sys/fs/cgroup/memory.events) | pids $(cat /sys/fs/cgroup/pids.current)"
echo "== MOUNTOUT505 DONE $(date -u +%T)"
