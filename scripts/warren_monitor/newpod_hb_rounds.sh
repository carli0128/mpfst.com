D=2026-12-11
M="[2026-12-11T06:20"
L=/root/supervisor/logs/warren.log
A() { awk -v m="$M" '/^\[20[0-9][0-9]-/ && !f && substr($0,1,length(m))>=m{f=1} f' $L; }
echo "== $(date -u +%H:%M:%S) heartbeat 'Round N' lines per hour $D (model success proxy):"; grep -E "^\[${D}T[0-9:.]+Z\] \[heartbeat\] \[[a-z_]+\] Round " $L | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== heartbeat 'Running:' per hour $D:"; grep -E "^\[${D}T[0-9:.]+Z\] \[heartbeat\] Running:" $L | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== heartbeat Round lines: last before / first after marker $M:"; grep -E '\[heartbeat\] \[[a-z_]+\] Round ' $L | awk -v m="$M" '$1 < m' | tail -1 | cut -c1-120; grep -E '\[heartbeat\] \[[a-z_]+\] Round ' $L | awk -v m="$M" '$1 > m' | head -1 | cut -c1-120
echo "== [heartbeat] Error lines (current log count / last 3):"; grep -cE '\[heartbeat\] (Error|Task error|Manual run error)' $L; grep -E '\[heartbeat\] (Error|Task error)' $L | tail -3 | cut -c1-160
echo "== task-engine lines since marker:"; A | grep -E 'task-engine|\[tasks\]' | cut -c1-150 | head -5
echo "== credit/API error lines since marker (timestamped or not):"; A | grep -E 'credit balance|Anthropic [45][0-9][0-9]|Haiku API error|Haiku call failed' | cut -c1-150 | tail -5
echo "== gmail personal token error count (current log) / last:"; grep -c 'personal token error' $L; grep 'personal token error' $L | tail -1 | cut -c1-120
echo "== voice-relay context pushes since marker (content never printed): $(A | grep -c '\[voice\] Context push')"
echo "== anything new since $M (routine + secrets filtered):"; A | grep -vE 'sk-ant|ASC_|EPERM|copyFileSync|ModuleJob|ModuleLoader|asyncRunEntry|archive_memory.mjs:|MEMORY archive failed|\[identity\] Loaded|Coherence sweep|Worldview refreshed|Live brain digest|Brain context refreshed|\[heartbeat\] (Running:|\[[a-z_]+\] (Round|Toolset))|\[tool\] (Executing|Truncating)|\[notify\] SSE client|\[office\] Network OK|\[field\] widget|\[ws\] WebSocket|\[cost\]|\[cache|\[thinking\]|\[refresh\]|\[digest\]|\[gate\]|\[context\]|\[liveact\]|\[apns\]|\[skills\]|\[bootstrap\]|\[startup\]|\[vantage-pulse\]|\[voice\] Context push|\[session\] (New session starting|Auto-processing ended|Session web_[0-9]+ too short|Processing ended session)|^\s*$' | cut -c1-160 | tail -40
echo "== HBROUNDS DONE"
