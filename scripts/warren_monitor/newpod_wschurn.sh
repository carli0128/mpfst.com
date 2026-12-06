L=/root/supervisor/logs/warren.log
echo "== $(date -u +%H:%M:%S) ws lines per hour today:"; grep -E '^\[2026-12-06' $L | grep '\[ws\]' | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== ws per hour Dec 5:"; grep -E '^\[2026-12-05' $L | grep '\[ws\]' | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== ws per hour Dec 4:"; grep -E '^\[2026-12-04' $L | grep '\[ws\]' | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== ws message kinds today (top 10, numbers normalized):"; grep -E '^\[2026-12-06' $L | grep '\[ws\]' | sed -E 's/^\[[^]]+\] \[ws\] //; s/[0-9a-f]{8,}…?/H/g; s/[0-9]+/N/g' | cut -c1-70 | sort | uniq -c | sort -rn | head -10
echo "== max 'N clients' today (top 3 with time):"; grep -E '^\[2026-12-06' $L | grep -oE '^\[[^]]+\] \[ws\] WebSocket (connected|disconnected) \([0-9]+ clients\)' | sed -E 's/^\[([^]]+)\].*\(([0-9]+) clients\)/\2 \1/' | sort -n | tail -3
echo "== max 'N clients' Dec 5:"; grep -E '^\[2026-12-05' $L | grep -oE '\[ws\] WebSocket (connected|disconnected) \([0-9]+ clients\)' | grep -oE '[0-9]+ clients' | sort -n | tail -1
echo "== last 10 ws lines:"; grep '\[ws\]' $L | tail -10 | cut -c1-120
echo "== gateway node 3337341: fds / threads / rss MB:"; ls /proc/3337341/fd | wc -l; grep -E 'Threads|VmRSS' /proc/3337341/status | tr '\n' ' '; echo
echo "== established TCP conns to 18789 (ss): $(ss -Htn state established '( sport = :18789 )' | wc -l) | from loopback: $(ss -Htn state established '( sport = :18789 )' | grep -c '127.0.0.1\|::1')"
echo "== apns/notify app-open lines today (count) and first/last:"; grep -E '^\[2026-12-06' $L | grep -c 'push token refreshed'; grep -E '^\[2026-12-06' $L | grep 'push token refreshed' | sed -n '1p;$p' | cut -c1-60
echo "== WSCHURN DONE"
