echo "== $(date -u +%T) pod uptime(s): $(cut -d' ' -f1 /proc/uptime) | pod id: $RUNPOD_POD_ID"
echo "== gateway: $(curl -s -m 5 localhost:18789/health | grep -oE '"uptime":[0-9]+')"
echo "== process start times:"; ps -eo pid,lstart,etimes,args | grep -E 'warren_supervisor.py|cloudflared tunnel|node warren_gateway.mjs' | grep -v grep | cut -c1-110
echo "== /post_start.sh: $(ls -la /post_start.sh 2>&1 | cut -c1-60)"
echo "== boot log last 3:"; tail -3 /workspace/warren_boot.log 2>&1 | cut -c1-120
echo "== supervisor status:"; curl -s -m 10 localhost:9999/status > /tmp/_st.json; python3 - <<'PY'
import json
d=json.load(open('/tmp/_st.json'))
def find(o):
    if isinstance(o,list) and o and isinstance(o[0],dict) and 'name' in o[0]: return o
    if isinstance(o,dict):
        vals=list(o.values())
        if vals and all(isinstance(v,dict) and 'status' in v for v in vals): return [dict(v,name=v.get('name',k)) for k,v in o.items()]
        for v in o.values():
            r=find(v)
            if r: return r
    return []
s=find(d); run=[x for x in s if x.get('status')=='running']
print(f"{len(run)} running / {len(s)} total"); print("NOT running:", ", ".join(x['name'] for x in s if x.get('status')!='running'))
for n in ['fuse_watchdog','cftunnel','warren','homeassistant','continuous_capture','vision','audio','lab_rtsp','lab_arm_tunnel','db_live','trading_guardian','speaker_verify','mediagen']:
    for x in s:
        if x['name']==n: print(f"   {n}: restarts={x.get('restart_count')} pid={x.get('pid')} exit={x.get('last_exit_code')} up={x.get('uptime_seconds')}")
PY
echo "== cloudflared procs (pid ppid etimes args):"; ps -eo pid,ppid,etimes,args | grep '[c]loudflared tunnel' | cut -c1-80
echo "== cloudflared count: $(pgrep -fc '^cloudflared tunnel')"
echo "== gpu: $(nvidia-smi --query-gpu=memory.used,memory.total,utilization.gpu --format=csv,noheader 2>&1)"
echo "== GPU processes:"; nvidia-smi --query-compute-apps=pid,used_memory --format=csv,noheader 2>/dev/null | while IFS=, read p m; do echo "   pid $p $m :: $(ps -o args= -p $p | cut -c1-40) $(ps -o etimes= -p $p)"; done
echo "== load: $(cat /proc/loadavg)"
echo "== mem (host-wide):"; free -g | head -2
echo "== top cpu:"; ps -eo pid,pcpu,pmem,etimes,args --sort=-pcpu | head -6 | cut -c1-100
echo "== backups (newest 3):"; ls -lt --time-style=+%F_%H:%M /workspace/warren-backups/ | awk 'NR>1 && NR<5{print "  ", $6, $7}'; N=$(ls -t /workspace/warren-backups | head -1); echo "   files in newest ($N): $(find /workspace/warren-backups/$N -type f | wc -l)"
echo "== autobackup log tail:"; tail -3 /root/supervisor/logs/autobackup.log
echo "== full backups listing:"; du -sh /workspace/warren-backups/warren-backup-* 2>/dev/null
echo "== ssh: failed attempts total $(lastb 2>/dev/null | wc -l) | successful logins $(last -F 2>/dev/null | grep -cE "pts|tty") | top source: $(lastb 2>/dev/null | awk "{print \$3}" | sort | uniq -c | sort -rn | head -2 | tr "\n" ";")"
echo "== 7796 owner: $(ss -ltnp 2>/dev/null | grep ':7796 ' | grep -oE 'pid=[0-9]+' | head -1) | lab_vision: $(curl -s -m 5 localhost:9999/status/lab_vision | grep -oE '"status": ?"[a-z]+"|"restart_count": ?[0-9]+' | tr '\n' ' ')"
echo "== continuous_capture: $(curl -s -m 5 localhost:9999/status/continuous_capture | grep -oE '"status": ?"[a-z]+"|"restart_count": ?[0-9]+' | tr '\n' ' ')"
echo "== ffmpeg procs: $(pgrep -c ffmpeg) | total procs: $(ls -d /proc/[0-9]* | wc -l)"
echo "== MOUNT: $(df -h /workspace 2>&1 | tail -1 | cut -c1-80) | gia-corpus ls: $(ls /workspace/gia-corpus >/dev/null 2>&1 && echo OK || echo FAIL) | ENOTCONN lines today: $(grep -h "$(date -u +%Y-%m-%d)" /root/supervisor/logs/*.log 2>/dev/null | grep -c ENOTCONN) | watchdog last: $(grep -hE 'ALERT|probe fail' /root/supervisor/logs/fuse_watchdog.log 2>/dev/null | tail -2 | cut -c1-60 | tr '\n' '|')"
echo "== CGROUP: max=$(cat /sys/fs/cgroup/memory.max) current=$(( $(cat /sys/fs/cgroup/memory.current)/1073741824 )) GB peak=$(( $(cat /sys/fs/cgroup/memory.peak 2>/dev/null || echo 0)/1073741824 )) GB | events: $(tr '\n' ' ' < /sys/fs/cgroup/memory.events)"
echo "== supervisor.log key-service lines today:"; grep -E "^\[$(date -u +%Y-%m-%d)" /root/supervisor/logs/supervisor.log | grep -E '\[(warren|cftunnel|trading_guardian|db_live|mediagen|fuse_watchdog)\]' | tail -12
echo "== DIAG DONE $(date -u +%T)"
