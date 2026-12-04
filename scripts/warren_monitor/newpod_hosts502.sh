echo "== $(date -u +%T) local gateway answers per Host header (/health):"; for h in jarvis trading voice ha voicetest robotarm; do printf "  %-10s " $h; curl -s -m 8 -o /tmp/_hh -w "%{http_code} %{time_total}s " -H "Host: $h.warrenfreeman.io" localhost:18789/health; head -c 100 /tmp/_hh; echo; done
echo "== backend ports listening?"; for p in 18789 8890 8889 3335 3337 7795 8123 8878; do printf "  %-6s %s\n" $p "$(ss -ltnp 2>/dev/null | grep -E ":$p " | grep -oE 'users:.*' | cut -c1-60)"; done
echo "== config.yml ingress:"; grep -E 'hostname|service' /root/.cloudflared/config.yml
echo "== cftunnel.log ERR/WRN last 2h (excl. dead backends 8123/3337/8878 and notification-stream cancels):"; awk -v b="$(date -u -d '-2 hours' +%Y-%m-%dT%H:%M)" '$0 >= b' /root/supervisor/logs/cftunnel.log | grep -E 'ERR|WRN' | grep -vE ':8123|:3337|:8878|notifications/stream' | tail -12 | cut -c1-200
echo "== cftunnel.log last 3:"; tail -3 /root/supervisor/logs/cftunnel.log | cut -c1-160
echo "== recently modified gateway files (last 6 h):"; find /root/warren-gateway -maxdepth 1 -type f -mmin -360 -printf '%TY-%Tm-%Td %TH:%TM %s %p\n' 2>/dev/null | sort | tail -10
echo "== HOSTS502 DONE $(date -u +%T)"
