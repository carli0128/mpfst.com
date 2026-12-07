L=/root/supervisor/logs/warren.log
echo "== $(date -u +%H:%M:%S) TRADING TURN lines today: $(grep -c '^\[2026-12-07.*\[TRADING TURN\]' $L) | total in log: $(grep -c '\[TRADING TURN\]' $L)"
grep '\[TRADING TURN\]' $L | tail -6 | grep -viE 'sk-ant|token' | cut -c1-170
echo "== trading/guardian lines since 14:25 (filtered, 170 chars):"
grep -E '\[trading\]|\[guardian\]|trading_guardian|\[bear_desk\]|\[daily_turn\]' $L | awk '$1 > "[2026-12-07T14:25"' | grep -viE 'sk-ant|token' | tail -12 | cut -c1-170
echo "== cannot-cd /root/public count (6 at 13:00):"; grep -c "can't cd to /root/public" $L
echo "== heartbeat Running lines 14:25-15:50:"
grep -E '^\[2026-12-07T1(4:[2-5]|5:[0-5])' $L | grep '\[heartbeat\] Running:' | cut -c1-110
echo "== trading-related supervisor logs:"; ls /root/supervisor/logs | grep -iE 'trading|guardian|market|options|scanner|db_live' | tr '\n' ' '; echo
for f in trading_guardian marketdata options_scanner scanner db_live; do [ -f /root/supervisor/logs/$f.log ] && { echo "-- $f.log (tail 3):"; tail -3 /root/supervisor/logs/$f.log | grep -viE 'sk-ant|token|secret' | cut -c1-150; }; done
echo "== /workspace/trading/public_daily newest 5 files (name mtime):"
ls -lt --time-style=+%m-%d_%H:%M /workspace/trading/public_daily 2>/dev/null | head -6 | awk '{print $6, $7}'
echo "== /root/kalshi/state.json mtime/size:"; stat -c '%y %s' /root/kalshi/state.json 2>&1 | cut -c1-60
echo "== TRADING DONE"
