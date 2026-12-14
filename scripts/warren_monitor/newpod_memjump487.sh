for i in 1 2 3; do
  echo "== $(date -u +%T) $(awk '/^(anon|file|inactive_file|active_file|shmem) /{printf "%s=%.2fG ",$1,$2/1073741824}' /sys/fs/cgroup/memory.stat) current=$(( $(cat /sys/fs/cgroup/memory.current)/1048576 ))MiB | $(tr '\n' ' ' < /sys/fs/cgroup/memory.events) | pids $(cat /sys/fs/cgroup/pids.current)"
  echo "-- top 8 RSS (MB pid ppid etimes comm argv0 nargs):"
  ps -eo rss=,pid=,ppid=,etimes=,comm=,args= --sort=-rss | head -8 | awk '{n=NF-5; printf "  %6d %7d %7d %7d %-10s %s nargs=%d\n", $1/1024, $2, $3, $4, $5, $6, n}'
  echo "-- young (<900 s) procs >200MB (MB pid ppid etimes comm):"
  ps -eo rss=,pid=,ppid=,etimes=,comm= --sort=-rss | awk '$1>204800 && $4<900 {printf "  %6d %7d %7d %5ds %s\n",$1/1024,$2,$3,$4,$5}'
  [ $i -lt 3 ] && sleep 30
done
echo "-- children of 935403 / 931075 / 871809 / 95922 (pid ppid rssMB etimes comm):"
for P in 935403 931075 871809 95922; do ps -o pid=,ppid=,rss=,etimes=,comm= --ppid $P | awk -v p=$P '{printf "  parent %s: %s %s %dMB %ss %s\n",p,$1,$2,$3/1024,$4,$5}'; done
echo "-- drafting/survey2cad-related procs (pid ppid rssMB etimes comm argv1-basename):"
ps -eo pid=,ppid=,rss=,etimes=,comm=,args= | grep -E 'drafting_board|outcome_render|gia_draft|survey2cad|bakeoff' | grep -v grep | awk '{split($7,a,"/"); printf "  %s %s %dMB %ss %s %s\n",$1,$2,$3/1024,$4,$5,a[length(a)]}' | sed -E 's/[0-9]{4,}([^ ]*)/<n>\1/g' | head -12
echo "-- local health: $(curl -s -o /dev/null -w '%{http_code} %{time_total}' -m 5 http://127.0.0.1:18789/health)"
echo "-- last log: $(tail -1 /root/supervisor/logs/warren.log | cut -c1-80)"
echo "== MEMJUMP DONE $(date -u +%T)"
