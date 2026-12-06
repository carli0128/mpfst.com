echo "== $(date -u +%H:%M:%S) glasses_vlm watch"
echo "orphan 2912285: $(ps -o pid,ppid,etimes,pcpu,rss -p 2912285 2>/dev/null | tail -1)"
echo "8894 owner: $(ss -ltnp 2>/dev/null | grep ':8894 ' | grep -oE 'pid=[0-9]+' | sort -u | tr '\n' ' ')"
curl -s -m 5 -o /dev/null -w "8894 health HTTP %{http_code} %{time_total}s\n" http://127.0.0.1:8894/health
echo "all server.py procs: "; ps -eo pid,ppid,etimes,args | grep '[p]ython3 server.py' | cut -c1-120
curl -s localhost:9999/status | python3 -c "
import json,sys
d=json.load(sys.stdin); sv=d if isinstance(d,list) else d.get('services',d)
if isinstance(sv,dict): sv=[dict(v,name=k) for k,v in sv.items()]
print('/status count',len(sv))
for s in sv:
    if isinstance(s,dict) and s.get('name')=='glasses_vlm': print('  supervised glasses_vlm:',{k:s.get(k) for k in ('status','pid','restart_count','last_exit_code','uptime_seconds')})
"
echo "services.json: $(stat -c %y /root/supervisor/services.json | cut -c1-19) entries $(python3 -c "import json;d=json.load(open('/root/supervisor/services.json'));print(len(d if isinstance(d,list) else d.get('services',d)))")"
echo "== supervisor.log reload/glasses lines since 02:00:"; grep -E '^\[2026-12-05 0[2-9]' /root/supervisor/logs/supervisor.log | grep -iE 'reload|glasses' | cut -c1-160 | tail -6
echo "== warren.log glasses/reload/OOM lines since 02:00:"; grep -E '^\[2026-12-05T0[2-9]' /root/supervisor/logs/warren.log | grep -iE 'glasses_vlm|/reload|cuda|out of memory' | grep -vE 'sk-ant|ASC_|AuthKey' | cut -c1-200 | tail -8
echo "== glasses server.log tail 3:"; tail -3 /workspace/glasses_vlm/server.log 2>/dev/null | cut -c1-160
echo "== server.log errors: $(grep -ciE 'error|traceback|cuda out of memory' /workspace/glasses_vlm/server.log 2>/dev/null)"
echo "== GPU: $(nvidia-smi --query-gpu=memory.used,memory.free,memory.total --format=csv,noheader)"
nvidia-smi --query-compute-apps=pid,used_memory --format=csv,noheader
echo "== dmesg/kern OOM or CUDA errors (last 5):"; (dmesg 2>/dev/null | grep -iE 'oom|cuda|xid' | tail -5) || echo "dmesg unavailable"
echo "== cloudflared 03:21 outcome:"; ps -eo pid,ppid,etimes,args | grep '[c]loudflared tunnel' | cut -c1-100
ls -la --time-style=+%F_%T /usr/local/bin/cloudflared* 2>/dev/null | awk '{print $6, $5, $7}'
grep -E '^\[2026-12-05 03:2' /root/supervisor/logs/supervisor.log | grep -i cftunnel | cut -c1-160 | tail -4
for f in /root/supervisor/logs/cftunnel.log; do [ -f "$f" ] && { echo "-- cftunnel.log 03:2x lines:"; grep -E '2026-12-05T03:2' "$f" | grep -iE 'update|upgrade|rename|version|Registered|Connection' | cut -c1-180 | tail -6; }; done
echo "== GLASSES_WATCH DONE"
