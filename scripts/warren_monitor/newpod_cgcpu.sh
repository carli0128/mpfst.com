echo "== $(date -u +%T) cpu.max: $(cat /sys/fs/cgroup/cpu.max) | cpu.pressure: $(tr '\n' ' ' < /sys/fs/cgroup/cpu.pressure)"
echo "== cpu.stat: $(grep -E 'throttled|nr_periods|usage_usec' /sys/fs/cgroup/cpu.stat | tr '\n' ' ')"
echo "== top cpu:"; ps -eo pid,pcpu,etimes,args --sort=-pcpu | head -8 | cut -c1-110
NP=$(pgrep -f '^node warren_gateway.mjs' | head -1); echo "== node gateway pcpu/rss/etimes: $(ps -o pcpu=,rss=,etimes= -p $NP)"
echo "== local health x3:"; for i in 1 2 3; do curl -s -m 8 -o /dev/null -w "HTTP %{http_code} %{time_total}s\n" localhost:18789/health; done
echo "== running tool children of node:"; ps -o pid,etimes,args --ppid $NP | tail -n +2 | cut -c1-140
echo "== CGCPU DONE"
