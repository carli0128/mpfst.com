echo "== $(date -u +%T) local health x3:"; for i in 1 2 3; do curl -s -m 8 -o /dev/null -w "HTTP %{http_code} %{time_total}s\n" localhost:18789/health; done
echo "== backlog 18789: $(ss -ltn 2>/dev/null | awk '$4 ~ /:18789$/ {print $2}')"
echo "== gateway status:"; curl -s -m 5 localhost:9999/status/warren; echo
NP=$(pgrep -f '^node warren_gateway.mjs' | head -1); echo "== node pid: $NP"
tr '\0' '\n' < /proc/$NP/environ 2>/dev/null | grep '^ANTHROPIC_API_KEY=' | sed -E 's/(ANTHROPIC_API_KEY=.{14}).*(.{6})$/\1...\2/'
echo "== gateway children:"; ps -o pid,etimes,args --ppid $NP 2>/dev/null | tail -n +2 | cut -c1-120; echo "(end children)"
echo "== /root/.env: $(stat -c %F /root/.env) $( [ -L /root/.env ] && echo "-> $(readlink /root/.env)")"; grep '^ANTHROPIC_API_KEY=' /root/.env | sed -E 's/(ANTHROPIC_API_KEY=.{14}).*(.{6})$/\1...\2/'
L=/root/supervisor/logs/warren.log
echo "== real auth errors (current log): $(grep -vE '\[tool\]|update_memory' $L | grep -cE 'Anthropic 401|authentication_error|invalid x-api-key')"
echo "== Anthropic non-200 lines (current log, excl. tool text):"; grep -E 'Anthropic (4|5)[0-9]{2}' $L | grep -vE '\[tool\]|update_memory' | tail -5 | cut -c1-200
echo "== SSE Chat lines (current log): $(grep -c 'SSE Chat \[' $L)"; grep 'SSE Chat \[' $L | tail -5 | cut -c1-170 | sed -E 's/[A-Za-z0-9_.-]{28,}/<tok>/g'
echo "== long run_command tool calls today (timeout >= 30):"; grep -E "^\[$(date -u +%Y-%m-%d)" $L | grep run_command | awk '{ if (match($0, /"timeout": ?[0-9]+/)) { t=substr($0, RSTART, RLENGTH); gsub(/[^0-9]/,"",t); if (t+0>=30) print substr($0,1,26), "timeout", t } }' | tail -8
echo "== warren.log last 4:"; tail -4 $L | cut -c1-160
echo "== SSE/connection errors (current log): $(grep -cE 'SSE Chat error|AggregateError|ECONN|ETIMEDOUT' $L)"; grep -E 'SSE Chat error|AggregateError|ECONN|ETIMEDOUT' $L | tail -4 | cut -c1-160
echo "== warren.log.1 mtime: $(stat -c %y /root/supervisor/logs/warren.log.1 2>/dev/null | cut -c1-19) | warren.log size: $(stat -c %s $L)"
echo "== trading_guardian: $(curl -s -m 5 localhost:9999/status/trading_guardian | grep -oE '"status": ?"[a-z]+"|"pid": ?[0-9]+|"uptime_seconds": ?[0-9]+|"restart_count": ?[0-9]+' | tr '\n' ' ')"
echo "== KEYCHECK2 DONE $(date -u +%T)"
