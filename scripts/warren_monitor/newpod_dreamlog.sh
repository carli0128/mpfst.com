cd /root/warren-gateway
echo "== $(date -u +%H:%M:%S) dream log for today:"; F=memories/dreams/2026-12-06_nightly.log; ls -la --time-style=+%H:%M:%S $F 2>&1 | awk '{print $6, $5, $7}'; grep -vE 'sk-ant|ASC_' $F 2>/dev/null | cut -c1-160 | tail -6
echo "== dreams dir newest 4:"; ls -t memories/dreams/ 2>/dev/null | head -4
echo "== MEMORY.md size/mtime now vs 64,014 B at 17:02 Dec 5:"; ls -la --time-style=+%m-%d_%H:%M identity/MEMORY.md | awk '{print $5, $6}'
echo "== cftunnel.log 03:21:0x-03:21:3x today (update outcome):"; grep -E '^2026-12-06T03:21:[0-3]' /root/supervisor/logs/cftunnel.log | grep -iE 'update|version|upgrade' | cut -c1-170 | head -4
echo "== proactive alerts now (count + titles, 5 max):"; curl -s -m 5 localhost:18789/api/alerts 2>/dev/null | head -c 600 | tr -d '\n' | cut -c1-600; echo
echo "== DREAMLOG DONE"
