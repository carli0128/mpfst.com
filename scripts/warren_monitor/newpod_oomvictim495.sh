echo "== OOMVICTIM495 $(date -u +%T)"
tr '\n' ' ' < /sys/fs/cgroup/memory.events; echo
echo "current MiB: $(( $(cat /sys/fs/cgroup/memory.current) / 1048576 ))"
echo "-- start times (pid ppid lstart etimes rss comm):"
ps -o pid,ppid,lstart,etimes,rss,comm -p 1091031,1167462,1145774,1166657,1146985,1172838,95922 2>/dev/null
echo "-- old run A/B pids alive?"
for p in 1137525 1137513 1140114 1140059 1146610 1150117 1148253 1151011 1163464 1165318 1151702 1123716; do if [ -d /proc/$p ]; then echo "$p alive $(awk '/^State/{print $2}' /proc/$p/status)"; else echo "$p gone"; fi; done
echo "-- ppid-1 python/bash/timeout orphans (pid etimes rss comm), known orphans excluded:"
ps -eo pid,ppid,etimes,rss,comm | awk '$2==1 && ($5=="python3" || $5=="bash" || $5=="timeout")' | grep -vE '^ *(2912285|1251469) '
echo "-- warren_drafter.log: mtime size | lines | kill-ish lines in last 300 (count) | HH:MM:SS of such lines since 19:20:"
DL=/root/supervisor/logs/warren_drafter.log
if [ -f "$DL" ]; then ls -l --time-style=full-iso "$DL" | awk '{print $6,$7,$5}'; wc -l < "$DL"; tail -300 "$DL" | grep -ciE 'kill|137|died|oom|exit code'; tail -300 "$DL" | grep -iE 'kill|137|died|oom|exit code' | grep -oE '19:[2-5][0-9]:[0-9]{2}' | sort -u | tr '\n' ' '; echo; else echo "no drafter log at $DL"; ls /root/supervisor/logs 2>/dev/null | grep -c drafter; fi
echo "-- children of 871809 / 880811 (pid etimes rss comm):"
for P in 1091031 1167462 1145774 1166657 1146985 1172838; do echo " parent $P:"; ps -o pid,etimes,rss,comm --ppid $P 2>/dev/null | tail -n +2; done
echo "-- grandchildren under 931075 (pid ppid etimes rss comm):"
ps -eo pid,ppid,etimes,rss,comm | awk '$2==1167462 || $2==1166657 || $2==1172838 || $2==1091031 || $2==1145774 || $2==1146985'
echo "-- warren.log oom/ENOMEM/SIGKILL today: $(grep -ciE 'ENOMEM|SIGKILL|out of memory' /root/warren-gateway/warren.log 2>/dev/null)"
echo "-- supervisor.log lines after 19:20 excl flappers:"
grep -E '^\[2026-12-14 19:[2-5]' /root/supervisor/logs/supervisor.log 2>/dev/null | grep -vE 'homeassistant|vision|audio|speaker_verify|glasses_vlm|lab_rtsp|lab_arm_tunnel' | tail -5
echo "-- brain_network / wif_refresh / go2rtc / db_live / fuse_watchdog / mediagen / warren_drafter pids:"
for s in brain_network wif_refresh go2rtc db_live fuse_watchdog mediagen warren_drafter continuous_capture cftunnel; do curl -s -m 5 http://127.0.0.1:9999/status | python3 -c "import sys,json; d=json.load(sys.stdin); d=d.get('services',d) if isinstance(d,dict) else d; L=d if isinstance(d,list) else list(d.values()); [print(' ',x.get('name'),x.get('status'),x.get('pid'),x.get('restart_count')) for x in L if x.get('name')=='$s']" 2>/dev/null; done
echo "== OOMVICTIM495 DONE $(date -u +%T)"
