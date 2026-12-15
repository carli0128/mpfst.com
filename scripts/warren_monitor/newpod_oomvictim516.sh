echo "== OOMVICTIM516 $(date -u +%T)"
tr '\n' ' ' < /sys/fs/cgroup/memory.events; echo
echo "current MiB: $(( $(cat /sys/fs/cgroup/memory.current) / 1048576 ))"
echo "-- start times (pid ppid lstart etimes rss comm):"
ps -o pid,ppid,lstart,etimes,rss,comm -p 1666414,1666415,1666436,1666437 2>/dev/null
echo "-- old run A/B pids alive?"
for p in 1650707 1650713 1677546 1677547 1677548 1637009 1637010 1618793 1618795 1642701 1645313 1597638 1597607 1665711; do if [ -d /proc/$p ]; then echo "$p alive $(awk '/^State/{print $2}' /proc/$p/status)"; else echo "$p gone"; fi; done
echo "-- ppid-1 python/bash/timeout orphans (pid etimes rss comm), known orphans excluded:"
ps -eo pid,ppid,etimes,rss,comm | awk '$2==1 && ($5=="python3" || $5=="bash" || $5=="timeout")' | grep -vE '^ *(2912285|1251469) '
echo "-- warren_drafter.log: mtime size | lines | kill-ish lines in last 300 (count) | HH:MM:SS of such lines since 19:20:"
DL=/root/supervisor/logs/warren_drafter.log
if [ -f "$DL" ]; then ls -l --time-style=full-iso "$DL" | awk '{print $6,$7,$5}'; wc -l < "$DL"; tail -300 "$DL" | grep -ciE 'kill|137|died|oom|exit code'; tail -300 "$DL" | grep -iE 'kill|137|died|oom|exit code' | grep -oE '19:[2-5][0-9]:[0-9]{2}' | sort -u | tr '\n' ' '; echo; else echo "no drafter log at $DL"; ls /root/supervisor/logs 2>/dev/null | grep -c drafter; fi
echo "-- children of 871809 / 880811 (pid etimes rss comm):"
for P in 1666414 1666436 727386; do echo " parent $P:"; ps -o pid,etimes,rss,comm --ppid $P 2>/dev/null | tail -n +2; done
echo "-- grandchildren under 931075 (pid ppid etimes rss comm):"
ps -eo pid,ppid,etimes,rss,comm | awk '$2==1666414 || $2==1666436 || $2==727386'
echo "-- warren.log oom/ENOMEM/SIGKILL today: $(grep -ciE 'ENOMEM|SIGKILL|out of memory' /root/warren-gateway/warren.log 2>/dev/null)"
echo "-- supervisor.log lines after 20:55 excl flappers + the warren loop:"
grep -E '^\[2026-12-15 (20:5[5-9]|2[1-3]):' /root/supervisor/logs/supervisor.log 2>/dev/null | grep -vE 'homeassistant|vision|audio|speaker_verify|glasses_vlm|lab_rtsp|lab_arm_tunnel|\[warren\] (Health check|Stopped|Auto-restarting|Started)' | tail -5
echo "-- brain_network / wif_refresh / go2rtc / db_live / fuse_watchdog / mediagen / warren_drafter pids:"
for s in brain_network wif_refresh go2rtc db_live fuse_watchdog mediagen warren_drafter continuous_capture cftunnel; do curl -s -m 5 http://127.0.0.1:9999/status | python3 -c "import sys,json; d=json.load(sys.stdin); d=d.get('services',d) if isinstance(d,dict) else d; L=d if isinstance(d,list) else list(d.values()); [print(' ',x.get('name'),x.get('status'),x.get('pid'),x.get('restart_count')) for x in L if x.get('name')=='$s']" 2>/dev/null; done
echo "== OOMVICTIM516 DONE $(date -u +%T)"
