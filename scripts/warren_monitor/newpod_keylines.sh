F=/workspace/.env
echo "== $(date -u +%H:%M:%S) ANTHROPIC_API_KEY lines in .env: $(grep -c '^ANTHROPIC_API_KEY=' $F) | lines mentioning ANTHROPIC anywhere: $(grep -c 'ANTHROPIC' $F)"
echo "== per-line (line#, raw length, value length after strip, sha256[0:10], mask):"
grep -n 'ANTHROPIC_API_KEY' $F | while IFS= read -r ln; do n=${ln%%:*}; raw=${ln#*:}; val=${raw#*=}; sval=$(printf '%s' "$val" | tr -d '\r\n"'"'"' ' ); printf 'line %s rawlen=%s vallen=%s sha=%s mask=%s commented=%s\n' "$n" "${#raw}" "${#sval}" "$(printf '%s' "$sval" | sha256sum | cut -c1-10)" "$(printf '%s' "$sval" | sed -E 's/^(.{14}).*(.{6})$/\1...\2/')" "$( printf '%s' "$raw" | grep -q '^#' && echo yes || echo no)"; done
echo "== gateway process env key (len, sha, mask, last 3 bytes escaped):"
NP=$(pgrep -f '^node warren_gateway.mjs' | head -1); echo "node pid: $NP"; v=$(tr '\0' '\n' < /proc/$NP/environ | grep -E '^ANTHROPIC_API_KEY=' | head -1 | cut -d= -f2-); printf 'len=%s sha=%s mask=%s tail=' "${#v}" "$(printf '%s' "$v" | sha256sum | cut -c1-10)" "$(printf '%s' "$v" | sed -E 's/^(.{14}).*(.{6})$/\1...\2/')"; printf '%s' "$v" | tail -c 3 | od -An -c | tr -s ' '; echo
echo "== normalized compare (strip all whitespace/quotes) env-file lines vs process:"
pv=$(printf '%s' "$v" | tr -d '\r\n" '); grep '^ANTHROPIC_API_KEY=' $F | cut -d= -f2- | while IFS= read -r x; do sx=$(printf '%s' "$x" | tr -d '\r\n"'"'"' '); [ "$sx" = "$pv" ] && echo "a .env line EQUALS the process key" || echo "a .env line DIFFERS from the process key (normalized)"; done
echo "== /v1/models per distinct .env key value and for the process key (never printed):"
i=0; grep '^ANTHROPIC_API_KEY=' $F | cut -d= -f2- | tr -d '\r"'"'"' ' | sort -u | while IFS= read -r k; do i=$((i+1)); printf 'env-value-%s (sha %s): ' "$i" "$(printf '%s' "$k" | sha256sum | cut -c1-10)"; curl -s -m 15 -o /dev/null -w "%{http_code}\n" https://api.anthropic.com/v1/models -H "x-api-key: $k" -H "anthropic-version: 2023-06-01"; done
printf 'process-key (sha %s): ' "$(printf '%s' "$pv" | sha256sum | cut -c1-10)"; curl -s -m 15 -o /dev/null -w "%{http_code}\n" https://api.anthropic.com/v1/models -H "x-api-key: $pv" -H "anthropic-version: 2023-06-01"
echo "== .env: what changed at 00:18 Dec 7? variable NAMES only, with line numbers (no values):"
grep -nE '^[A-Z_]+=' $F | cut -d= -f1 | tail -15 | tr '\n' ' '; echo
echo "== backup copies of .env with mtimes (names only):"; ls -la --time-style=+%m-%d_%H:%M /workspace/.env* /root/warren-gateway/.env* 2>/dev/null | awk '{print $6, $5, $7}'
echo "== how the gateway loads .env (dotenv / custom), first 3 matching lines, 110 chars:"; grep -nE "dotenv|readFileSync\('/root/\.env'|/workspace/\.env|\.env'" /root/warren-gateway/warren_gateway.mjs | head -3 | cut -c1-110
echo "== Claude Code (claude -p) auth source on the pod: ~/.claude settings keys (names only):"; ls -la --time-style=+%m-%d_%H:%M /root/.claude/.credentials.json /root/.claude/settings.json 2>/dev/null | awk '{print $6, $5, $7}'; grep -oE '"(apiKeyHelper|ANTHROPIC_API_KEY|env)"' /root/.claude/settings.json 2>/dev/null | sort -u | tr '\n' ' '; echo
echo "== KEYLINES DONE"
