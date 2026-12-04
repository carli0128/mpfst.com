C=/sys/fs/cgroup; st() { grep -E "^$1 " $C/memory.stat | awk '{printf "%d", $2/1073741824}'; }
echo "== $(date -u +%T) cgroup: current=$(( $(cat $C/memory.current)/1073741824 )) GB | anon=$(st anon) GB | file=$(st file) GB | shmem=$(( $(grep -E '^shmem ' $C/memory.stat | awk '{print $2}')/1048576 )) MB | peak=$(( $(cat $C/memory.peak)/1073741824 )) GB | max=$(( $(cat $C/memory.max)/1073741824 )) GB"
echo "== top RSS (MB):"; ps -eo rss,pid,etimes,args --sort=-rss | head -8 | awk 'NR>1{printf "   %6d %7d %8d %s %s %s\n", $1/1024, $2, $3, $4, $5, $6}'
echo "== supervisor.log [warren]/[cftunnel]/[trading_guardian] lines today:"; grep -E "^\[$(date -u +%Y-%m-%d)" /root/supervisor/logs/supervisor.log | grep -E '\[(warren|cftunnel|trading_guardian)\]'
echo "== supervisor start lines today:"; grep -E "^\[$(date -u +%Y-%m-%d)" /root/supervisor/logs/supervisor.log | grep -iE 'supervisor (start|boot)|Starting supervisor|loaded [0-9]+ services' | tail -3
echo "== fuse_watchdog log tail:"; tail -2 /root/supervisor/logs/fuse_watchdog.log 2>/dev/null | cut -c1-120
echo "== MEM DONE"
