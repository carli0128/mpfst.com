L=/root/supervisor/logs/warren.log
echo "== $(date -u +%H:%M:%S) who launched the timeclock grep (tool lines 21:15-21:25 mentioning timeclock/grep -ril):"; awk '/^\[2026-12-06T21:1[5-9]/||/^\[2026-12-06T21:2[0-5]/' $L | grep -E 'timeclock|grep -ril' | cut -c1-200 | head -5
echo "== heartbeat Running lines 21:15-21:25:"; awk '/^\[2026-12-06T21:1[5-9]/||/^\[2026-12-06T21:2[0-5]/' $L | grep -E '\[heartbeat\] Running:|run_command.*timeout|Tool timeout|timed out' | cut -c1-160 | head -8
G=$(pgrep -f 'grep -ril timeclock' | head -1)
if [ -n "$G" ]; then r1=$(grep rchar /proc/$G/io | awk '{print $2}'); sleep 15; r2=$(grep rchar /proc/$G/io | awk '{print $2}'); echo "== grep $G rchar delta over 15 s: $(( (r2-r1)/1048576 )) MB; state: $(awk '{print $3}' /proc/$G/stat); wchan: $(cat /proc/$G/wchan 2>/dev/null)"; echo "== grep stdout target:"; readlink /proc/$G/fd/1; else echo "grep gone"; fi
echo "== cgroup max events now: $(grep '^max' /sys/fs/cgroup/memory.events)"
echo "== GREPWHO DONE"
