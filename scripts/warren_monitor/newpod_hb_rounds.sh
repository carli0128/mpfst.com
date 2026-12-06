cd /root/warren-gateway; L=/root/supervisor/logs/warren.log
echo "== $(date -u +%H:%M:%S) heartbeat 'Round N' lines per hour today (model success proxy):"; grep -E '^\[2026-12-06T[0-9:.]+Z\] \[heartbeat\] \[[a-z_]+\] Round ' $L | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== heartbeat 'Running:' per hour today:"; grep -E '^\[2026-12-06T[0-9:.]+Z\] \[heartbeat\] Running:' $L | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== heartbeat Round lines: last before / first after the marker 2026-12-06T09:19:"; grep -E '\[heartbeat\] \[[a-z_]+\] Round ' $L | awk '$1 < "[2026-12-06T09:19"' | tail -1 | cut -c1-120; grep -E '\[heartbeat\] \[[a-z_]+\] Round ' $L | awk '$1 > "[2026-12-06T09:19"' | head -1 | cut -c1-120
echo "== how runHeartbeatTask handles an API error (lines after the fetchJSON call):"; B=$(grep -n 'async function runHeartbeatTask' warren_gateway.mjs | head -1 | cut -d: -f1); sed -n "$((B+46)),$((B+75))p" warren_gateway.mjs | grep -nE 'resp|error|throw|content|catch|log\(' | cut -c1-150 | head -14
echo "== [heartbeat] Error lines today:"; grep -cE '\[heartbeat\] (Error|Task error|Manual run error)' $L; grep -E '\[heartbeat\] (Error|Task error)' $L | tail -3 | cut -c1-160
echo "== task-engine: what does it log on success, and task-engine lines since 02:00?"; grep -nE "console\.(log|error)\('\[task-engine\]" warren_task_engine.mjs | cut -c1-140 | head -8; echo "-- task-engine lines in log 19:30-20:00:"; awk '/^\[2026-12-06T02:0/{f=1} f' $L | grep -E 'task-engine|\[tasks\]' | cut -c1-150 | head -5
echo "== gmail personal token error count today / first:"; grep -c 'personal token error' $L; grep 'personal token error' $L | head -1 | cut -c1-120
echo "== anything new since 09:19 (secrets filtered):"; awk -v m="[2026-12-06T09:19" '!f && substr($0,1,length(m))>=m{f=1} f' $L | grep -vE 'sk-ant|ASC_|EPERM|copyFileSync|ModuleJob|ModuleLoader|asyncRunEntry|archive_memory.mjs:' | cut -c1-150 | tail -40
echo "== HBROUNDS DONE"
