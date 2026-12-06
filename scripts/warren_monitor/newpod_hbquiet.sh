L=/root/supervisor/logs/warren.log
echo "== $(date -u +%H:%M:%S) last 3 heartbeat lines of any kind:"; grep -E '\[heartbeat\]' $L | tail -3 | cut -c1-160
echo "== heartbeat Running per hour Dec 5:"; grep -E '^\[2026-12-05T[0-9:.]+Z\] \[heartbeat\] Running:' $L | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== heartbeat Round per hour Dec 5:"; grep -E '^\[2026-12-05T[0-9:.]+Z\] \[heartbeat\] \[[a-z_]+\] Round ' $L | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== heartbeat Running per hour Dec 4:"; grep -E '^\[2026-12-04T[0-9:.]+Z\] \[heartbeat\] Running:' $L | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== first Running line Dec 5 after 05:00 / Dec 4 after 05:00:"; grep -E '^\[2026-12-05T(0[5-9]|1[0-9])[0-9:.]+Z\] \[heartbeat\] Running:' $L | head -1 | cut -c1-120; grep -E '^\[2026-12-04T(0[5-9]|1[0-9])[0-9:.]+Z\] \[heartbeat\] Running:' $L | head -1 | cut -c1-120
echo "== heartbeat non-Round lines 04:55-05:10 Dec 6:"; awk '/^\[2026-12-06T04:5[5-9]/||/^\[2026-12-06T05:0/' $L | grep -E '\[heartbeat\]' | grep -v ' Round ' | cut -c1-160 | tail -8
echo "== heartbeat pause/quiet/skip lines today:"; grep -E '^\[2026-12-06' $L | grep -E '\[heartbeat\]' | grep -iE 'pause|disabl|skip|quiet|sleep|dnd|window' | cut -c1-160 | tail -5
cd /root/warren-gateway
echo "== quiet-hours / schedule logic in gateway (grep):"; grep -n -iE 'quiet.?hours|QUIET_|isQuiet|nightMode|sleep.?hours|activeHours|HEARTBEAT_(START|END|HOURS)|dnd' warren_gateway.mjs | head -10 | cut -c1-170
echo "== heartbeat task defs file:"; ls -la heartbeats*.json config/heartbeats*.json 2>/dev/null | head; grep -n -oE '"(hours|activeHours|quietHours|schedule|windows?)"[^,}]*' heartbeats.json 2>/dev/null | head -5
echo "== local health:"; curl -s -m 5 -o /dev/null -w "health %{http_code} %{time_total}s\n" http://127.0.0.1:18789/health
echo "== consciousness lines per hour today:"; grep -E '^\[2026-12-06' $L | grep -E '\[consciousness\]' | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== all log lines per hour today:"; grep -E '^\[2026-12-06' $L | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== HBQUIET DONE"
