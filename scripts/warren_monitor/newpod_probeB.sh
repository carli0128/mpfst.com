L=/root/supervisor/logs/warren.log; M="[2026-12-16T00:00"; R="[2026-12-14T13:35"; O=/root/supervisor/logs/options_scanner.log
aft() { awk -v m="$M" '$1 ~ /^\[2026/ && $1 > m' $L; }
echo "== TURNS after M $(date -u +%T)"; aft | grep -E 'SSE Chat \[' | grep -oE '^\[[^]]*\] \[control\] SSE Chat \[[^]]*\]' | cut -c1-60
echo "-- cost rounds"; aft | grep -E '\[cost\] SSE round|SSE Chat \[' | grep -oE '^\[[^]]*\] \[cost\] SSE round [0-9]+: ~\$[0-9.]+|^\[[^]]*\] \[control\] SSE Chat \[[^]]*\]' | cut -c1-70 | tail -40
echo "COST CAP after M: $(aft | grep -c 'COST CAP') all-log: $(grep -c 'COST CAP' $L) images after M: $(aft | grep -ci 'image')"
echo "cache after M: $(aft | grep -c '\[cache\]') written>50k: $(aft | grep '\[cache\]' | grep -oE '[0-9]+ written' | awk '$1>50000' | wc -l) 0cached: $(aft | grep '\[cache\]' | grep -c ' 0 cached')"; aft | grep '\[cache\]' | tail -4 | cut -c1-120
echo "-- error lines"; aft | grep -E 'SSE Chat error|Anthropic timeout|socket hang up|Thinking block|EPIPE|Saved failure note|Extraction failed|Unexpected end of JSON' | cut -c1-120 | tail -6
echo "-- tool histogram"; aft | grep -oE '\[tool\] Executing: [a-z_]+' | awk '{print $3}' | sort | uniq -c | sort -rn | head -16
echo "SSE Chat total: $(grep -c 'SSE Chat \[' $L) dec11 web turns: $(grep '^\[2026-12-14' $L | grep -c 'SSE Chat \[web')"
echo "-- per-turn last cost"; grep '^\[2026-12-14' $L | grep -E '\[cost\] SSE round|SSE Chat \[web' | awk '/SSE Chat \[web/ {if(t!="") print t, c; t=substr($1,2,19); c=0; next} /SSE round/ {match($0,/~\$[0-9.]+/); c=substr($0,RSTART+2,RLENGTH-2)} END{if(t!="") print t, c}' | awk '{s+=$2; a[NR]=$0} END{for(i=NR-3;i<=NR;i++) if(i>0) print a[i]; printf "SUM %.2f over %d turns\n", s, NR}'
echo "extraction failed dec11: $(grep '^\[2026-12-14' $L | grep -c 'Extraction failed') sessions processed dec11: $(grep '^\[2026-12-14' $L | grep -c 'Session processed')"
echo "== FREEZES since 00:00 Dec 16"; grep -nE '^\[2026-12-1[01]T' $L | python3 -c '
import sys,re
prev=None; pts=None; prevline=""
for l in sys.stdin:
    m=re.match(r"(\d+):\[(2026-12-1[01]T\d\d:\d\d:\d\d)",l)
    if not m: continue
    full=m.group(2); ts=full[11:]; d=int(full[9])
    h,mi,s=map(int,ts.split(":")); t=d*86400+h*3600+mi*60+s
    if prev is not None and full>="2026-12-16T00:00:00":
        gap=t-prev
        if gap>=15 and "[tool] Executing: run_command" in prevline:
            print(f"{pts} gap {gap}s")
    prev=t; pts=full[5:]; prevline=l
'
echo "run_command after M: $(aft | grep -c '\[tool\] Executing: run_command')"
echo "gcm Max rounds dec11: $(grep '^\[2026-12-14' $L | grep 'gia_corpus_monitor' | grep -c 'Max rounds') gcm lines after M: $(aft | grep -c gia_corpus_monitor)"
echo "-- heartbeat tasks after M"; aft | grep -E '\[heartbeat\] \[[a-z_]+\] (Running|Round|Max rounds)|\[heartbeat\] Running' | sed -E 's/(Round [0-9]+: [0-9]+ tool call\(s\)).*/\1/' | cut -c1-110 | tail -30
echo "Running/Round after M: $(aft | grep -c '\[heartbeat\].*Running')/$(aft | grep -c '\[heartbeat\].*Round')"
for h in 00 01 02; do echo "hour $h: Round $(grep "^\[2026-12-14T$h" $L | grep -c '\[heartbeat\].*Round') Running $(grep "^\[2026-12-14T$h" $L | grep -c '\[heartbeat\].*Running')"; done
echo "heartbeat Error total: $(grep -c '\[heartbeat\] Error' $L) cftunnel cancels dec11 broad: $(grep '2026-12-14' /root/supervisor/logs/cftunnel.log | grep -c 'context canceled')"
echo "== TRADING TURN after M: $(aft | grep -c 'TRADING TURN') dec11: $(grep '^\[2026-12-14' $L | grep -c 'TRADING TURN')"
echo "-- notify warn/info after M"; aft | grep -E '\[notify\] \[(warn|info)' | cut -c1-100 | tail -5
echo "scanner: $(tail -1 $O | grep -oE 'Waiting for [a-z +-]+\.\.\. \([0-9]+ min\)|[Ss]can[a-z]*') lines today: $(grep -c '2026-12-14' $O)"
echo "cant-cd: $(grep -c "can't cd to /root/public" $L)"
ls -lt --time-style=+%T /workspace/trading/public_daily | head -6 | awk '{print $6,$5,$7}'
echo "== STABILITY"; curl -s localhost:9999/status | python3 -c '
import sys,json; d=json.load(sys.stdin); s=d["services"]
for k in ("warren","warren_drafter","glasses_vlm","speaker_verify"):
    v=s.get(k,{}); print(k, v.get("status"), v.get("pid"), "rc", v.get("restart_count"), "lec", v.get("last_exit_code"))
print("services", len(s), "running", sum(1 for v in s.values() if v.get("status")=="running"))'
ps -o pid,lstart,etimes -p 727386 | tail -1
for i in 1 2 3 4; do curl -s -o /dev/null -w 'local %{http_code} %{time_total}\n' -m 5 localhost:18789/health; done; ss -ltn | awk '$4 ~ /:18789$/ {print "backlog", $2}'
echo "key proc: $(tr '\0' '\n' < /proc/727386/environ | grep '^ANTHROPIC_API_KEY=' | sha256sum | cut -c1-10) len $(tr '\0' '\n' < /proc/727386/environ | grep '^ANTHROPIC_API_KEY=' | wc -c) env: $(sed -n '10p' /root/.env | sha256sum | cut -c1-10) $(readlink /root/.env)"
K=$(tr '\0' '\n' < /proc/727386/environ | grep '^ANTHROPIC_API_KEY=' | cut -d= -f2-); echo "models: $(curl -s -o /dev/null -w '%{http_code}' -m 15 -H "x-api-key: $K" -H 'anthropic-version: 2023-06-01' https://api.anthropic.com/v1/models)"; unset K
echo "cloudflared: $(pgrep -x cloudflared | tr '\n' ' ') sched_restart: $(tail -1 /root/warren-gateway/logs/scheduled_restart.log | cut -c1-40)"
echo "-- identity after M"; aft | grep '\[identity\]' | cut -c1-110 | tail -3
echo "CRITICAL after M: $(aft | grep -c CRITICAL)"
echo "strict auth since R: $(awk -v r="$R" '$1 ~ /^\[2026/ && $1 > r' $L | grep -i 'anthropic' | grep -E '401|authentication_error|invalid x-api-key' | grep -vE '\[tool\]|\[task-engine\]|\[initiative\]' | wc -l) non-200 since R: $(awk -v r="$R" '$1 ~ /^\[2026/ && $1 > r' $L | grep -iE 'anthropic.*(status|HTTP) ?[45][0-9][0-9]|[45][0-9][0-9].*anthropic' | grep -vE '\[tool\]|\[task-engine\]|\[initiative\]' | wc -l)"
echo "-- error-ish after M"; aft | grep -iE 'error|fail|exception' | grep -vE '\[tool\] Executing|Error count|\[glasses_vlm\]|Failed to parse (pulse|assumptions) from Sonnet|\[skills\] matched|liveact\] read error ignored|diff review|\[task-engine\]|\[initiative\]|NOISE GATE' | cut -c1-130 | tail -8
a=$(awk '/^usage_usec/{print $2}' /sys/fs/cgroup/cpu.stat); sleep 10; b=$(awk '/^usage_usec/{print $2}' /sys/fs/cgroup/cpu.stat); echo "cpu 10s: $(( (b-a)/100000 ))%"
echo "services.json: $(python3 -c 'import json;print(len(json.load(open("/root/supervisor/services.json"))))') $(stat -c '%y' /root/supervisor/services.json | cut -c1-19)"
echo "-- GPU $(nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader)"; nvidia-smi --query-compute-apps=pid,used_memory --format=csv,noheader | while IFS=, read p m; do echo "$p $(tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | head -2 | xargs -n1 basename 2>/dev/null | tr '\n' ' ') $m"; done
echo "orphan 2912285 etimes: $(ps -o etimes= -p 2912285 2>/dev/null | tr -d ' ') 8894: $(curl -s -o /dev/null -w '%{http_code}' -m 5 localhost:8894/health)"
echo "MEMORY.md: $(stat -c '%s %y' /root/warren-gateway/identity/MEMORY.md | cut -c1-28) Created goal after M: $(aft | grep -c 'Created goal')"
echo "-- ws clients after M"; aft | grep -E 'SSE client|\[ws\].*(connect|client)' | cut -c1-90 | tail -4
echo "-- anything new after M"; aft | grep -vE '\[identity\]|MEMORY archive|\[consciousness\]|SSE client|\[apns\]|\[liveact\]|push token|\[task-engine\]|\[initiative\]|INITIATIVE|\[skills\]|\[referent\]|\[vendor_llm\]|\[heartbeat\]|\[tool\]|\[cost\]|\[session\]|negation|\[widget\]|\[spatial\]|\[cc_async\]|\[CC\]|SSE Chat|\[digest\]|\[refresh\]|\[office\]|\[field\]|\[ws\]|\[gia_ops\]|\[notify\] (SSE|Task)|\[cache\]|\[cache-probe\]|\[gate\]|\[context\]|\[thinking\]|\[vantage-pulse\]|\[negation-gate\]|\[noise-gate\]|\[primer\]|\[trading\]|\[market\]|\[guardian\]|\[procmem\]|\[outcomes\]|\[outcome\]|\[glasses_vlm\]|\[glasses\]|\[glasses_tts\]|\[voice\]|\[correction\]|Attached|File uploaded|\[verify\]|\[drafting\]' | cut -c1-150 | tail -30
echo "warren.log: $(stat -c %s $L) last: $(tail -1 $L | cut -c1-21)"; echo "B DONE $(date -u +%T)"
