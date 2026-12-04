echo "== $(date -u +%T) /proc/net/sockstat:"; cat /proc/net/sockstat | head -3
echo "== ss -s:"; ss -s | head -3
echo "== top fd holders (fds pid comm):"; for p in /proc/[0-9]*; do n=$(ls $p/fd 2>/dev/null | wc -l); [ "$n" -gt 200 ] && echo "$n $(basename $p) $(cat $p/comm 2>/dev/null) $(cut -c1-60 $p/cmdline 2>/dev/null | tr '\0' ' ')"; done | sort -rn | head -10
NP=$(pgrep -f '^node warren_gateway.mjs' | head -1); echo "== node gateway fds: $(ls /proc/$NP/fd | wc -l) | limit: $(grep 'open files' /proc/$NP/limits | awk '{print $4, $5}') | socket fds: $(ls -l /proc/$NP/fd 2>/dev/null | grep -c socket)"
echo "== node socket states (ss -tanp for node):"; ss -tanp 2>/dev/null | grep "pid=$NP," | awk '{print $1}' | sort | uniq -c | sort -rn | head
echo "== all TCP states:"; ss -tan 2>/dev/null | awk 'NR>1{print $1}' | sort | uniq -c | sort -rn | head -8
echo "== unix sockets: $(ss -xa 2>/dev/null | wc -l) | udp: $(ss -uan 2>/dev/null | wc -l)"
echo "== FDCHECK DONE $(date -u +%T)"
