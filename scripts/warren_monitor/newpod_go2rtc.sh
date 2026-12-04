P=$(pgrep -x go2rtc | head -1); echo "== $(date -u +%T) go2rtc pid $P: fds=$(ls /proc/$P/fd | wc -l) | limit: $(grep 'open files' /proc/$P/limits | awk '{print $4, $5}') | rss=$(( $(awk '/VmRSS/{print $2}' /proc/$P/status)/1024 )) MiB | up=$(ps -o etimes= -p $P)s"
echo "== fd kinds:"; ls -l /proc/$P/fd 2>/dev/null | awk '{print $NF}' | sed -E 's/\[[0-9]+\]//; s/:.*//' | sort | uniq -c | sort -rn | head -5
sleep 30; echo "== fds after 30 s: $(ls /proc/$P/fd | wc -l)"
echo "== go2rtc TCP sockets by state/peer (ss):"; ss -tanp 2>/dev/null | grep "pid=$P," | awk '{print $1, $5}' | sed -E 's/:[0-9]+$//' | sort | uniq -c | sort -rn | head -8
echo "== supervisor view: $(curl -s -m 5 localhost:9999/status/go2rtc | tr -d '\n ' | cut -c1-200)"
L=/root/supervisor/logs/go2rtc.log; echo "== go2rtc.log: size $(stat -c %s $L 2>/dev/null) | lines today $(grep -c "$(date -u +%Y-%m-%d)" $L 2>/dev/null) | top messages today:"; grep "$(date -u +%Y-%m-%d)" $L 2>/dev/null | sed -E 's/^[^ ]+ [^ ]+ //; s/[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/IP/g; s/rtsp:\/\/[^ ]+/rtsp:\/\/REDACTED/g' | cut -c1-110 | sort | uniq -c | sort -rn | head -6
echo "== streams configured (names only): $(grep -A200 '^streams:' /root/go2rtc.yaml /root/warren-gateway/go2rtc.yaml /root/*/go2rtc.yaml 2>/dev/null | grep -oE '^  [A-Za-z0-9_-]+:' | tr -d ' :' | tr '\n' ' ' | cut -c1-200)"
echo "== who connects to go2rtc (listening ports): $(ss -ltnp 2>/dev/null | grep "pid=$P," | awk '{print $4}' | tr '\n' ' ')"
echo "== GO2RTC DONE $(date -u +%T)"
