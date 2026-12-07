L=/root/supervisor/logs/warren.log
echo "== $(date -u +%H:%M:%S) market_scan today (Running / Round / tool lines):"
grep -E '^\[2026-12-07T1[01]:' $L | grep -E '\[heartbeat\] (Running:.*market_scan|\[market_scan\])' | cut -c1-150
echo "== market_scan Running lines Dec 4 (weekday precedent):"
grep -E '^\[2026-12-04T1[01]:' $L | grep -E '\[heartbeat\] Running:.*market_scan' | cut -c1-120
echo "== all heartbeat Running lines 11:00-12:10 today:"
grep -E '^\[2026-12-07T1(1:|2:0)' $L | grep '\[heartbeat\] Running:' | cut -c1-120
echo "== first heartbeat Running after 12:00 today:"
grep -E '^\[2026-12-07T12:' $L | grep '\[heartbeat\] Running:' | head -1 | cut -c1-120
echo "== heartbeat_log.jsonl tail 3 (task + ts only):"
tail -3 /root/warren-gateway/heartbeat_log.jsonl 2>/dev/null | sed -E 's/"(summary|result|output|text)":"[^"]{0,400}"/"\1":"<omitted>"/g' | cut -c1-200
echo "== trading lines today (count) + TRADING TURN count:"; grep -cE '^\[2026-12-07.*\[(trading|guardian)\]' $L; grep -c '\[TRADING TURN\]' $L
echo "== MEMORY.md size/mtime:"; stat -c '%s %y' /root/warren-gateway/MEMORY.md | cut -c1-40
echo "== MARKETSCAN DONE"
