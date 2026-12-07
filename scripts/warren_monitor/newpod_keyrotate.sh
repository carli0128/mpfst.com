# Warren Anthropic key rotation on the primary pod. NEVER contains a key.
# Usage from the session (key only in the driver's env, never in a file):
#   cd $S && { printf "K='%s'\n" "$NEWKEY"; cat newpod_keyrotate.sh; } | POD_ID=3p7eo5boahtr1b POD_TOKEN=... PODTERM=new timeout 260 python3 podrun2.py 240 2>&1 \
#     | grep -v '^> *$' | sed -E 's/sk-ant-[a-z0-9]+-[A-Za-z0-9_-]{20,}/<KEY-REDACTED>/g'
# Steps: test the key (GET /v1/models must be 200; a 400 "not scoped to a workspace" means an org-level
# sk-ant-usr- key, which Warren cannot use), back up .env, write the key through the /root/.env symlink,
# restart the gateway via the supervisor, wait, verify the new process holds the new key and no 401s follow.
[ -n "$K" ] || { echo "K not set"; exit 1; }
echo "== $(date -u +%H:%M:%S) candidate key: len=${#K} sha=$(printf '%s' "$K" | sha256sum | cut -c1-10) mask=$(printf '%s' "$K" | sed -E 's/^(.{14}).*(.{6})$/\1...\2/')"
code=$(curl -s -m 20 -o /tmp/models_test.json -w '%{http_code}' https://api.anthropic.com/v1/models -H "x-api-key: $K" -H "anthropic-version: 2023-06-01")
echo "== /v1/models with candidate: $code"
if [ "$code" != 200 ]; then head -c 300 /tmp/models_test.json; echo; rm -f /tmp/models_test.json; echo "== NOT INJECTED (key rejected)"; exit 0; fi
echo "== models listed: $(grep -o '"id"' /tmp/models_test.json | wc -l)"; rm -f /tmp/models_test.json
echo "== before: .env sha=$(grep '^ANTHROPIC_API_KEY=' /workspace/.env | cut -d= -f2- | tr -d '\r\n' | sha256sum | cut -c1-10) lines=$(grep -c '^ANTHROPIC_API_KEY=' /workspace/.env) | /root/.env -> $(readlink /root/.env)"
B=/workspace/.env.bak.$(date -u +%Y%m%d_%H%M)_keyrot
cp -p /workspace/.env "$B" 2>/dev/null || cp /workspace/.env "$B"; echo "== backup written: $B ($(stat -c %s "$B") B)"
sed -i --follow-symlinks "s|^ANTHROPIC_API_KEY=.*|ANTHROPIC_API_KEY=$K|" /root/.env 2>&1 | grep -v 'preserving permissions'
echo "== after inject: .env sha=$(grep '^ANTHROPIC_API_KEY=' /workspace/.env | cut -d= -f2- | tr -d '\r\n' | sha256sum | cut -c1-10) lines=$(grep -c '^ANTHROPIC_API_KEY=' /workspace/.env) size=$(stat -c %s /workspace/.env) | /root/.env is $( [ -L /root/.env ] && echo "still a symlink -> $(readlink /root/.env)" || echo 'NOW A REGULAR FILE')"
echo "== /v1/models with the value now in .env: $(curl -s -m 20 -o /dev/null -w '%{http_code}' https://api.anthropic.com/v1/models -H "x-api-key: $(grep '^ANTHROPIC_API_KEY=' /workspace/.env | cut -d= -f2- | tr -d '\r\n')" -H 'anthropic-version: 2023-06-01')"
echo "== gateway before restart: $(curl -s -m 5 http://127.0.0.1:9999/status/warren | tr -d '\n ' | cut -c1-160)"
echo "== $(date -u +%H:%M:%S) restarting warren via supervisor:"; curl -s -m 20 -X POST http://127.0.0.1:9999/restart/warren | tr -d '\n'; echo
sleep 100
echo "== $(date -u +%H:%M:%S) after 100 s: $(curl -s -m 5 http://127.0.0.1:9999/status/warren | tr -d '\n ' | cut -c1-200)"
for i in 1 2 3; do curl -s -m 10 -o /dev/null -w "local health %{http_code} %{time_total}s\n" http://127.0.0.1:18789/health; done
NP=$(pgrep -f '^node warren_gateway.mjs' | head -1); echo "== new node pid: $NP | process key sha: $(tr '\0' '\n' < /proc/$NP/environ 2>/dev/null | grep '^ANTHROPIC_API_KEY=' | cut -d= -f2- | tr -d '\n' | sha256sum | cut -c1-10)"
L=/root/supervisor/logs/warren.log; M="[$(date -u -d '-130 sec' +%Y-%m-%dT%H:%M)"
echo "== log lines since restart (filtered, 140 chars, last 25):"
awk -v m="$M" '/^\[20[0-9][0-9]-/ && !f && substr($0,1,length(m))>=m{f=1} f' $L | grep -vE 'sk-ant|ASC_|\[ws\]|\[identity\]|\[skills\]|\[bootstrap\]|\[cache|\[field\]|\[office\]|\[notify\] SSE client|\[tool\] Executing' | cut -c1-140 | tail -25
echo "== 401 lines after restart: $(awk -v m="$M" '/^\[20[0-9][0-9]-/ && !f && substr($0,1,length(m))>=m{f=1} f' $L | grep -c '401')"
echo "== KEYROTATE DONE $(date -u +%H:%M:%S)"
