echo "== get_trading_positions handler context (warren_gateway.mjs 5947-5968, 125 chars, read-only):"
sed -n '5947,5968p' /root/warren-gateway/warren_gateway.mjs | grep -viE 'sk-ant|token|secret|key' | cut -c1-125
echo "== candidate real locations of the script it calls:"
for d in /root/trading /root/trading_mirror /root/trading_recovered /root/trading_failover /workspace/trading; do printf "%s: " $d; ls $d 2>/dev/null | grep -iE "\.py$" | head -6 | tr "\n" " "; echo; done
echo "== HANDLER DONE"
