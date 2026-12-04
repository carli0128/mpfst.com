C=/sys/fs/cgroup
echo "== $(date -u +%T) memory.current=$(( $(cat $C/memory.current)/1048576 )) MiB | memory.stat top 14 (MiB):"; sort -k2 -n -r $C/memory.stat | head -14 | awk '{printf "   %-22s %8.0f\n", $1, $2/1048576}'
echo "== swap: $(cat $C/memory.swap.current 2>/dev/null) | zswap: $(cat $C/memory.zswap.current 2>/dev/null)"
echo "== sum of process RSS: $(ps -eo rss= | awk '{s+=$1} END{printf "%.0f MiB over %d procs", s/1024, NR}')"
echo "== bash procs: $(ps -C bash -o rss= | awk '{s+=$1} END{printf "%d procs, %.0f MiB", NR, s/1024}') | jupyter terminal shells (children of jupyter): $(pgrep -P $(pgrep -f 'jupyter' | head -1) 2>/dev/null | wc -l)"
echo "== geesefs: $(ps -C geesefs -o pid=,rss=,etimes= | awk '{printf "pid %s rss %.0f MiB up %ss", $1, $2/1024, $3}')"
echo "== biggest RSS 12:"; ps -eo rss,pid,args --sort=-rss | head -13 | awk 'NR>1{printf "   %6.0f MiB %7d %s %s %s\n", $1/1024, $2, $3, $4, $5}'
echo "== ssh log sources: $(ls /var/log 2>/dev/null | tr '\n' ' ')"
echo "== lastb count: $(lastb 2>/dev/null | wc -l) | journal ssh failed: $(journalctl -u ssh -u sshd --no-pager 2>/dev/null | grep -c 'Failed password') | sshd log in supervisor logs: $(ls /root/supervisor/logs 2>/dev/null | grep -i ssh | tr '\n' ' ')"
echo "== MEMSTAT DONE"
