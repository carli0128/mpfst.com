L=/root/supervisor/logs/warren.log
echo "== $(date -u +%H:%M:%S) dream_nightly today: heartbeat lines 03:55-04:20 (dream/EPIPE/Error) + public-health gap evidence:"
awk '/^\[2026-12-06T03:5[5-9]/{f=1} /^\[2026-12-06T04:2/{f=0} f' $L | grep -E 'dream|heartbeat\] (Running|Error|\[dream)|EPIPE|SIGTERM|alive' | cut -c1-160 | head -14
echo "== gap in warren.log timestamps between 04:00 and 04:15 (longest silence, s):"
awk '/^\[2026-12-06T04:(0|1[0-5])/{ t=substr($1,13,8); split(t,a,":"); s=a[1]*3600+a[2]*60+a[3]; if(p!="" && s-p>g){g=s-p; at=t} p=s } END{printf "%d s ending at %s\n", g, at}' $L
echo "== dream log (newest file in logs matching dream):"; F=$(ls -t /root/warren-gateway/logs/*dream* 2>/dev/null | head -1); echo "$F"; [ -n "$F" ] && tail -4 "$F" | cut -c1-160
echo "== gateway status + uptime now:"; curl -s -m 5 localhost:9999/status/warren | tr -d '\n' | grep -oE '"(uptime_seconds|restart_count|pid)": ?[0-9]+' | tr '\n' ' '; echo
echo "== supervisor.log warren/cftunnel lines today:"; grep -E '^\[2026-12-06' /root/supervisor/logs/supervisor.log | grep -E '\[(warren|cftunnel|trading_guardian|go2rtc|embedding_server)\]' | cut -c1-120 | head -8
echo "== cftunnel.log today 03:2x:"; grep -E '^2026-12-06T03:2' /root/supervisor/logs/cftunnel.log 2>/dev/null | cut -c1-170 | head -6
echo "== cloudflared binaries:"; ls -la --time-style=+%m-%d_%H:%M /usr/local/bin/cloudflared* | awk '{print $6, $5, $7}'
echo "== backup 20261206:"; ls -d /workspace/warren-backups/warren-backup-2026120[56] /workspace/warren-backups/warren-backup-20261129 2>&1 | cut -c1-120; tail -3 /root/supervisor/logs/autobackup.log 2>/dev/null | cut -c1-150
echo "== DREAM06 DONE"
