echo "== $(date -u +%H:%M:%S) grep process (pid ppid etimes pcpu rss args):"; ps -eo pid,ppid,etimes,pcpu,rss,args | grep -E 'grep -ril timeclock' | grep -v 'grep -E' | cut -c1-140
G=$(pgrep -f 'grep -ril timeclock' | head -1)
if [ -n "$G" ]; then
  echo "== grep $G io:"; grep -E 'rchar|read_bytes' /proc/$G/io | tr '\n' ' '; echo
  echo "== grep $G cwd / current file (fd 3..5):"; readlink /proc/$G/cwd; ls -l /proc/$G/fd 2>/dev/null | awk '{print $NF}' | grep -vE '^/dev|pipe|socket|^$' | tail -3
  echo "== ancestry:"; P=$G; for i in 1 2 3 4 5 6; do P=$(ps -o ppid= -p $P 2>/dev/null | tr -d ' '); [ -z "$P" ] || [ "$P" = "0" ] && break; echo "  $P $(ps -o etimes=,args= -p $P | cut -c1-120)"; done
else echo "grep gone"; fi
echo "== cc_async jobs alive (job_wrap / claude -p):"; ps -eo pid,ppid,etimes,args | grep -E 'job_wrap|claude -p' | grep -v grep | cut -c1-150
echo "== cgroup memory now:"; C=/sys/fs/cgroup; echo "current=$(( $(cat $C/memory.current)/1073741824 )) GB peak=$(( $(cat $C/memory.peak)/1073741824 )) GB"; grep -E '^(anon|file|file_mapped|shmem|slab) ' $C/memory.stat | awk '{printf "%s=%.1fGB ", $1, $2/1073741824}'; echo; grep -E 'max|oom' $C/memory.events | tr '\n' ' '; echo
sleep 20; echo "== events after 20 s:"; grep -E '^max' /sys/fs/cgroup/memory.events
echo "== geesefs process (rss MB, etimes) + mount health:"; ps -eo pid,etimes,rss,args | grep -E '[g]eesefs' | awk '{printf "  pid %s up %ss rss %d MB\n", $1, $2, $3/1024}'; timeout 10 ls /workspace/gia-corpus >/dev/null 2>&1 && echo "  ls /workspace/gia-corpus OK" || echo "  ls /workspace/gia-corpus FAILED/timeout"
echo "== geesefs/fuse errors last hour (dmesg + fuse_watchdog log tail 2):"; dmesg 2>/dev/null | grep -iE 'fuse|geesefs|out of memory|oom' | tail -3; tail -2 /root/supervisor/logs/fuse_watchdog.log 2>/dev/null | cut -c1-140
echo "== warren.log ENOTCONN/EIO today:"; grep -E '^\[2026-12-06' /root/supervisor/logs/warren.log | grep -cE 'ENOTCONN|EIO|Transport endpoint'
echo "== gateway node rss/fds:"; NP=$(pgrep -f '^node warren_gateway.mjs' | head -1); echo "node pid $NP"; grep VmRSS /proc/$NP/status; ls /proc/$NP/fd | wc -l
echo "== scheduled_restart.log tail 3:"; tail -3 /root/warren-gateway/logs/scheduled_restart.log 2>/dev/null | cut -c1-140
echo "== files modified under /root/warren-gateway in last 90 min (top 12, no node_modules/logs):"; find /root/warren-gateway -maxdepth 2 -type f -mmin -90 -not -path '*/node_modules/*' -not -path '*/logs/*' -not -name '*.log' -printf '%TY-%Tm-%Td %TH:%TM %p\n' 2>/dev/null | sort | tail -12
echo "== GREPMEM DONE"
