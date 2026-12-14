echo "== $(date -u +%FT%TZ)"
L=/root/supervisor/logs/warren.log
NP=$(pgrep -f '^node warren_gateway' | head -1); PK=$(tr '\0' '\n' < /proc/$NP/environ | grep '^ANTHROPIC_API_KEY=' | cut -d= -f2-)
echo "== /v1/models with PROCESS key (sha $(printf '%s' "$PK" | sha256sum | cut -c1-10) len ${#PK} prefix ${PK:0:11}): HTTP $(curl -s -o /dev/null -w '%{http_code}' -m 15 https://api.anthropic.com/v1/models -H "x-api-key: $PK" -H 'anthropic-version: 2023-06-01')"
echo "== process env ANTHROPIC_* names (name=len):"; tr '\0' '\n' < /proc/$NP/environ | grep -E '^ANTHROPIC' | awk -F= '{print "   "$1"="length($0)-length($1)-1}'
echo "== /workspace/.env ANTHROPIC lines (lineno name=valuelen):"; grep -nE '^#?ANTHROPIC' /workspace/.env | awk -F= '{split($1,a,":"); print "   line "a[1]" "a[2]"="length($0)-length($1)-1}'
echo "== .env lines $(wc -l < /workspace/.env) size $(stat -c %s /workspace/.env) mtime $(stat -c %y /workspace/.env | cut -c1-19) | backups: $(ls /workspace/.env.bak* 2>/dev/null | wc -l) newest $(ls -t /workspace/.env.bak* 2>/dev/null | head -1 | xargs -r stat -c '%y' | cut -c1-19)"
echo "== other env files with ANTHROPIC (count of matching lines, names only):"; for f in /root/warren-gateway/.env /root/.env.local /root/warren-gateway/.env.local /root/supervisor/.env; do [ -f "$f" ] && echo "   $f: $(grep -cE '^ANTHROPIC' $f) lines mtime $(stat -c %y $f | cut -c1-19)"; done; echo "   /root/secrets entries: $(ls /root/secrets 2>/dev/null | wc -l) | /workspace/secrets entries: $(ls /workspace/secrets 2>/dev/null | wc -l)"
echo "== services.json warren entry env var names:"; python3 -c "
import json;d=json.load(open('/root/supervisor/services.json'));w=[x for x in d if x.get('name')=='warren'][0];print('   keys:',sorted(w.keys()));e=w.get('env') or {};print('   env names:',sorted(e.keys()) if isinstance(e,dict) else e);print('   env_file:',w.get('env_file'),'cwd:',w.get('cwd'))" 2>&1 | cut -c1-200
echo "== how the gateway loads the key (grep, no values):"; grep -nE 'ANTHROPIC_API_KEY' /root/warren-gateway/warren_gateway.mjs | head -6 | cut -c1-150
echo "== key rotation evidence in warren.log (masked, last 6):"; grep -E 'key rotat|API key|ANTHROPIC_API_KEY|\.env' $L | grep -E '^\[2026-12-1[1-4]' | tail -6 | sed -E 's/sk-ant-[a-z0-9]+-[A-Za-z0-9_-]{20,}/<KEY-REDACTED>/g' | cut -c1-150
echo "== model-probe / 401 lines today (last 5, masked):"; grep -E '^\[2026-12-14T' $L | grep -E '401|model-probe|probe' | tail -5 | cut -c1-140
echo "== 13:33 crash context (warren.log 13:33:00-13:34:00, masked, excl cache/ws):"; awk '$1>"[2026-12-14T13:33:00" && $1<"[2026-12-14T13:34:00"' $L | grep -vE '\[ws\]|\[cache' | tail -12 | cut -c1-140
echo "== restart tool calls today (masked):"; grep -E '^\[2026-12-14T' $L | grep -E 'Executing: (restart|run_command)' | awk '$1>"[2026-12-14T13:25" && $1<"[2026-12-14T13:36"' | cut -c1-80
echo "== Dec 11 scheduled window outcome (supervisor.log 10:55-11:30):"; awk '$0 >= "[2026-12-11 10:55" && $0 < "[2026-12-11 11:31"' /root/supervisor/logs/supervisor.log | grep -vE 'lab_rtsp|lab_arm_tunnel|glasses_vlm|speaker_verify|homeassistant|continuous_capture|\[vision\]|\[audio\]' | cut -c1-110
echo "== Transport endpoint lines per day:"; grep 'Transport endpoint' /root/supervisor/logs/supervisor.log | cut -c2-11 | sort | uniq -c | tail -6
echo "== fuse_watchdog ALERT lines since Dec 11:"; grep ALERT /root/supervisor/logs/fuse_watchdog.log | awk '$1>="2026-12-11"' | cut -c1-110 | tail -8
echo "== MEMORY: current $(( $(cat /sys/fs/cgroup/memory.current)/1048576 )) MiB | $(grep -E '^(anon|file|inactive_file|active_file) ' /sys/fs/cgroup/memory.stat | awk '{printf "%s=%.1fGiB ",$1,$2/1073741824}') | $(tr '\n' ' ' < /sys/fs/cgroup/memory.events)"
echo "== top RSS (MiB pid ppid etimes argv0 basename):"; ps -eo rss=,pid=,ppid=,etimes=,args= --sort=-rss | head -12 | awk '{a=$5; sub(/.*\//,"",a); b=$6; sub(/.*\//,"",b); printf "   %6d %8d %8d %8d %s %s\n",$1/1024,$2,$3,$4,a,b}'
echo "== user pipeline procs: survey2cad $(pgrep -fc 'survey2cad') gia_draft $(pgrep -fc 'gia_draft') bakeoff $(pgrep -fc bakeoff) python3-stdin $(pgrep -fc '^python3 -$')"
echo "== supervisor.log Dec 14 all non-flapping:"; grep '^\[2026-12-14' /root/supervisor/logs/supervisor.log | grep -vE 'lab_rtsp|lab_arm_tunnel|glasses_vlm|speaker_verify|homeassistant|continuous_capture|\[vision\]|\[audio\]' | cut -c1-110
echo "== warren restarts per day (supervisor.log Started lines):"; grep -E '\[warren\] Started' /root/supervisor/logs/supervisor.log | cut -c2-11 | sort | uniq -c | tail -5
echo "== B DONE $(date -u +%T)"
