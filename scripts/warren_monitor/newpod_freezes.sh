# Gateway event-loop freeze accounting (run on the pod via podrun2.py).
# A synchronous run_command (item 9) blocks the whole Node gateway until the command
# returns or hits its 120 s timeout; during that window /health, chat, SSE and websockets
# all stall and cloudflared logs "Incoming request ended abruptly: context canceled".
# Prints per-day totals for today and yesterday, the worst gaps, and the tunnel-side evidence.
L=/root/supervisor/logs/warren.log
T=$(date -u +%F); Y=$(date -u -d yesterday +%F)
echo "== $(date -u +%H:%M:%S) run_command freeze accounting for $Y and $T (gap from a tool 'Executing' line to the next log line):"
T="$T" Y="$Y" python3 - <<'PY'
import re,datetime,collections,os
L='/root/supervisor/logs/warren.log'; days=(os.environ['Y'],os.environ['T'])
pat=re.compile(r'^\[((?:%s|%s)T\d\d:\d\d:\d\d\.\d+)Z\] (\[[^\]]+\]) ?(.*)' % days)
prev=None;prevtool=None;prevday=None
S=collections.defaultdict(lambda:collections.defaultdict(float))
worst=[]
for line in open(L,errors='replace'):
    m=pat.match(line)
    if not m: continue
    t=datetime.datetime.fromisoformat(m.group(1)); day=m.group(1)[:10]
    if prev is not None and prevtool:
        gap=(t-prev).total_seconds(); s=S[prevday]
        if gap>=10: s[prevtool+'_n']+=1; s[prevtool+'_s']+=gap
        if prevtool=='run_command' and 118<=gap<=125: s['rc_timeouts']+=1
        if prevtool=='run_command' and gap>=60: worst.append((prev.strftime('%m-%d %H:%M:%S'),int(gap)))
    tag=m.group(2); rest=m.group(3); prevtool=None
    if tag=='[tool]' and rest.startswith('Executing: '):
        name=rest[11:].split('(')[0]; S[day][name+'_calls']+=1; prevtool=name
    prev=t; prevday=day
for d in sorted(S):
    s=S[d]
    print(f"  {d}: run_command calls {int(s['run_command_calls'])} | gaps>=10s {int(s['run_command_n'])} totaling {int(s['run_command_s'])}s | ~120s timeouts {int(s['rc_timeouts'])} || camera_snapshot gaps>=10s {int(s['camera_snapshot_n'])} ({int(s['camera_snapshot_s'])}s) || get_system_status gaps>=10s {int(s['get_system_status_n'])} ({int(s['get_system_status_s'])}s)")
print("  run_command gaps >= 60 s (last 12):")
for w in worst[-12:]: print('    ',*w)
PY
echo "== cftunnel 'context canceled' at origin 18789 per day (clients that gave up waiting on the frozen gateway):"
grep -E 'Incoming request ended abruptly' /root/supervisor/logs/cftunnel.log | grep 'originService=http://localhost:18789' | cut -c1-10 | sort | uniq -c | tail -6
echo "== today's cancelled requests (time + path, query strings stripped):"
grep -E "^${T}.*Request failed.*ended abruptly" /root/supervisor/logs/cftunnel.log | sed -E 's/^(.{20}).*dest=([^ ?]+).*/\1 \2/' | tail -10
echo "== FREEZES DONE $(date -u +%H:%M:%S)"
