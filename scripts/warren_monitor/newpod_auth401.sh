L=/root/supervisor/logs/warren.log
echo "== $(date -u +%H:%M:%S) 401 lines: count / first / last (timestamped only):"
grep -c '401' $L; grep -E '^\[2026-12-07.*(Anthropic 401|invalid x-api-key)' $L | head -1 | cut -c1-110; grep -E '^\[2026-12-07.*(Anthropic 401|invalid x-api-key)' $L | tail -1 | cut -c1-110
echo "== last successful Anthropic call evidence (last cost line / last Round line):"
grep '\[cost\] SSE round' $L | tail -1 | cut -c1-80; grep -E '\[heartbeat\] \[[a-z_]+\] Round ' $L | tail -1 | cut -c1-110
echo "== Round lines per hour 13-15 today:"; grep -E '^\[2026-12-07T1[3-5]:[0-9:.]+Z\] \[heartbeat\] \[[a-z_]+\] Round ' $L | cut -c13-14 | sort | uniq -c | tr '\n' ' '; echo
echo "== .env files (mtime size) + symlink:"; stat -c '%y %s %n' /workspace/.env /root/.env 2>&1 | cut -c1-80; readlink /root/.env
echo "== key identity: sha256 prefix of .env key vs gateway process env key (values never printed):"
k1=$(grep -E '^ANTHROPIC_API_KEY=' /workspace/.env | head -1 | cut -d= -f2- | tr -d '\r\n"' | sha256sum | cut -c1-10); NP=$(pgrep -f '^node warren_gateway.mjs' | head -1); k2=$(tr '\0' '\n' < /proc/$NP/environ | grep -E '^ANTHROPIC_API_KEY=' | cut -d= -f2- | tr -d '\r\n' | sha256sum | cut -c1-10); echo "env-file=$k1 gateway-proc=$k2 $( [ "$k1" = "$k2" ] && echo SAME || echo DIFFERENT )"
echo "== other ANTHROPIC_* names in .env (names only):"; grep -oE '^ANTHROPIC_[A-Z_]+' /workspace/.env | sort -u | tr '\n' ' '; echo
echo "== direct check with .env key: /v1/models + a 1-token messages HEAD-style check is NOT done (rule); models only:"
curl -s -m 15 -o /dev/null -w "models %{http_code}\n" https://api.anthropic.com/v1/models -H "x-api-key: $(grep -E '^ANTHROPIC_API_KEY=' /workspace/.env | head -1 | cut -d= -f2- | tr -d '\r\n\"')" -H "anthropic-version: 2023-06-01"
echo "== vendor failover lines today (count) + first:"; grep -c 'vendor failover (anthropic-401)' $L; grep 'vendor failover (anthropic-401)' $L | head -1 | cut -c1-110
echo "== trading notify warnings since 14:25 (filtered, 150 chars):"; grep -E '^\[2026-12-07T1[45].*\[notify\] \[warning\] Trading' $L | grep -viE 'sk-ant|token' | cut -c1-150
echo "== claude -p / CC jobs since 13:00 (dispatch lines):"; grep -nE '^\[cc_async\] cc_async_[0-9]+ started' $L | tail -2 | cut -d: -f2- | cut -c1-110
echo "== app opens (push token refreshed) today:"; grep -c 'push token refreshed' $L
echo "== AUTH401 DONE"
