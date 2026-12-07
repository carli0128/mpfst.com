echo "== $(date -u +%H:%M:%S) gateway references to /root/public (file:line, 110 chars, secrets filtered):"
grep -rn --include='*.mjs' --include='*.js' --include='*.py' --include='*.sh' --include='*.json' '/root/public' /root/warren-gateway /root/supervisor 2>/dev/null | grep -v node_modules | grep -viE 'sk-ant|token|key=' | cut -c1-110 | head -12
echo "== get_trading_positions handler (first 3 matching lines, 110 chars):"
grep -n 'get_trading_positions' /root/warren-gateway/warren_gateway.mjs | head -3 | cut -c1-110
grep -rn 'public_daily' /root/warren-gateway/warren_gateway.mjs 2>/dev/null | head -3 | cut -c1-110
echo "== /workspace/trading/public_daily contents (names only, 8):"; ls /workspace/trading/public_daily 2>/dev/null | head -8 | tr '\n' ' '; echo
echo "== /root dirs:"; ls -d /root/*/ 2>/dev/null | tr '\n' ' '; echo
echo "== PUBLIC DONE"
