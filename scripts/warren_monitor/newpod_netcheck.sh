echo "== $(date -u +%T) anthropic reachability:"; for i in 1 2; do curl -s -m 20 -o /dev/null -w "api.anthropic.com %{http_code} dns=%{time_namelookup}s tls=%{time_appconnect}s total=%{time_total}s\n" https://api.anthropic.com/v1/models; done
echo "== dns: $(getent hosts api.anthropic.com | head -1)"
echo "== resolv: $(grep nameserver /etc/resolv.conf | head -2 | tr '\n' ' ')"
echo "== sockets summary:"; ss -s | head -3
echo "== recent SSE/connection errors (current log):"; grep -E 'SSE Chat error|AggregateError|ECONN|ETIMEDOUT' /root/supervisor/logs/warren.log | tail -5 | cut -c1-200
echo "== cftunnel.log last 5:"; tail -5 /root/supervisor/logs/cftunnel.log | cut -c1-160
echo "== NETCHECK DONE"
