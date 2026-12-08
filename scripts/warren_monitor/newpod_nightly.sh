# Nightly-outcome probe for the Warren monitor (run on the pod via podrun2.py, any time after ~04:30 UTC).
# Reads what the 03:21 cloudflared self-update, the 03:37 autobackup and the 04:01 dream_nightly heartbeat did,
# plus the cgroup OOM counters, the FUSE watchdog tail, Claude Code job outcomes and the task-engine goal cadence.
# Prints no chat text, no secrets, no prompt bodies.
L=/root/supervisor/logs/warren.log; C=/root/supervisor/logs/cftunnel.log; SL=/root/supervisor/logs/supervisor.log
T=$(date -u +%F); TD=$(date -u +%Y%m%d)
echo "== $(date -u +%H:%M:%S) NIGHTLY OUTCOMES for $T"
echo "-- (a) cloudflared 03:2x update lines + process count + binary:"
grep -E "^${T}T03:2.*(update|Update)" $C | cut -c1-180 | tail -3
echo "   cloudflared procs: $(pgrep -c -x cloudflared) (expect 2: 369485 supervised + orphan 2458007) | binary: $(ls -l --time-style=+%m-%d_%H:%M /usr/local/bin/cloudflared | awk '{print $5, $6}')"
echo "-- (b) autobackup: log tail 2, directory list, and which of the last 7 days is missing:"
tail -2 /root/supervisor/logs/autobackup.log | cut -c1-160
ls /workspace/warren-backups/ | tr '\n' ' '; echo
for i in 6 5 4 3 2 1 0; do d=$(date -u -d "$T - $i day" +%Y%m%d); [ -d /workspace/warren-backups/warren-backup-$d ] || echo "   MISSING warren-backup-$d"; done
[ -d /workspace/warren-backups/warren-backup-$TD ] && echo "   today's backup: $(du -sh /workspace/warren-backups/warren-backup-$TD | cut -f1) / $(find /workspace/warren-backups/warren-backup-$TD -type f | wc -l) files"
echo "   (prune is 'ls -dt | tail -n +8 | xargs rm -rf' in /root/tools/nightly_backup.sh:68 — mtime order is unreliable on geesefs)"
echo "-- (c) dream_nightly: heartbeat lines today, Error count, dream log verdict, MEMORY.md size:"
grep -E "^\[${T}T0[3-5].*\[dream_nightly\]" $L | grep -vE 'Toolset' | cut -c1-120 | tail -4
echo "   [heartbeat] Error lines total: $(grep -c '\[heartbeat\] Error' $L) | last: $(grep '\[heartbeat\] Error' $L | tail -1 | cut -c1-90)"
DL=/root/warren-gateway/memories/dreams/${T}_nightly.log
[ -f "$DL" ] && grep -E 'attempt|NOT APPLIED|APPLIED|DREAM |FAILED|SKIP' "$DL" | cut -c1-170 | tail -5 || echo "   no dream log for $T yet"
ls -l --time-style=+%H:%M:%S /root/warren-gateway/identity/MEMORY.md | awk '{print "   MEMORY.md", $5, "B at", $6}'
echo "   identity warning latest: $(grep '\[identity\]' $L | tail -1 | grep -oE '[0-9]+ chars \(~[0-9]+ tokens\)')"
echo "   archive_memory failures today: $(grep -cE "^\[${T}.*MEMORY archive failed" $L)"
echo "-- (d) gateway freeze around the dream (longest gap 04:00-04:20, s):"
grep -E "^\[${T}T04:(0|1)" $L | cut -c2-20 | python3 -c '
import sys,datetime
ts=[datetime.datetime.fromisoformat(l.strip()) for l in sys.stdin if l.strip()]
g=[(int((b-a).total_seconds()),b.strftime("%H:%M:%S")) for a,b in zip(ts,ts[1:])]
print("   ", max(g) if g else "no lines")'
echo "-- (e) heartbeat Rounds / Running per hour 03,04,05 (05 should be 0 = quiet window):"
for h in 03 04 05; do printf "   h%s Rounds %s Running %s\n" $h "$(grep -cE "^\[${T}T$h:[0-9:.]+Z\] \[heartbeat\] \[[a-z_]+\] Round " $L)" "$(grep -cE "^\[${T}T$h:[0-9:.]+Z\] \[heartbeat\] Running" $L)"; done
echo "-- (f) cgroup memory.events (baseline Dec 8 06:00: max 160182 oom 1 oom_kill 1) + current/peak GB:"
echo "   $(tr '\n' ' ' < /sys/fs/cgroup/memory.events) | current $(( $(cat /sys/fs/cgroup/memory.current) / 1073741824 )) GB peak $(( $(cat /sys/fs/cgroup/memory.peak 2>/dev/null || echo 0) / 1073741824 )) GB"
echo "-- (g) fuse_watchdog last 3 ALERT lines (ET timestamps) + supervisor ENOTCONN lines today:"
grep -E 'ALERT' /root/supervisor/logs/fuse_watchdog.log | tail -3 | cut -c1-110
echo "   supervisor.log 'Transport endpoint' today: $(grep -cE "^\[${T}.*Transport endpoint" $SL) (first: $(grep -E "^\[${T}.*Transport endpoint" $SL | head -1 | cut -c1-21))"
echo "-- (h) Claude Code jobs started today (id status error[:60]) and alive claude -p processes:"
python3 - <<'PY'
import json,datetime,os
T=datetime.datetime.utcnow().strftime('%Y-%m-%d')
j=json.load(open('/root/warren-gateway/jobs/index.json')); jobs=j if isinstance(j,list) else (j.get('jobs') or list(j.values()))
for x in jobs:
    if not isinstance(x,dict): continue
    s=str(x.get('started') or x.get('startedAt') or '')
    if s.startswith(T): print('   ',x.get('id'),x.get('status'),str(x.get('error') or '')[:60])
PY
echo "   alive: $(pgrep -fc '^claude -p') claude -p process(es)"
echo "-- (i) task-engine goals created today (times) + 'Restore Trading Agent' goal total:"
grep -E "^\[${T}.*\[task-engine\] Created goal" $L | cut -c13-20 | tr '\n' ' '; echo
echo "   Restore-Trading-Agent goals in goals.json: $(grep -c 'Restore Trading Agent' /root/warren-gateway/tasks/goals.json)"
echo "== NIGHTLY DONE $(date -u +%H:%M:%S)"
