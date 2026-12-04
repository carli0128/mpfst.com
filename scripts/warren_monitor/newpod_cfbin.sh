echo "== $(date -u +%T) cloudflared binaries:"; ls -la --time-style=+%FT%T /usr/local/bin/cloudflared* 2>&1
echo "== metrics ports listening:"; ss -tlnp 2>/dev/null | grep cloudflared | awk '{print $4, $6}'
for port in $(ss -tlnp 2>/dev/null | grep cloudflared | awk '{print $4}' | sed 's/.*://'); do echo "-- metrics :$port"; curl -s -m 3 127.0.0.1:$port/metrics | grep -E '^cloudflared_tunnel_ha_connections|^build_info' | cut -c1-160 | head -3; done
echo "== cftunnel.log since 03:21:13 — register/unregister/retry lines:"; awk '$0 >= "2026-12-04T03:21:13"' /root/supervisor/logs/cftunnel.log | grep -E 'Unregistered|Retrying|Registered tunnel|Lost connection|reconnect|Initiating shutdown' | cut -c1-160 | head -10
echo "== supervisor cftunnel status:"; curl -s 127.0.0.1:9999/status/cftunnel
echo "== CFBIN DONE $(date -u +%T)"
