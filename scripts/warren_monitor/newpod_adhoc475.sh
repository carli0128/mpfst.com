R="[2026-12-14T13:35:17"
L=/root/supervisor/logs/warren.log
echo "== non-200 since R (R=$R) masked:"
awk -v r="$R" '$1 ~ /^\[2026/ && $1 > r' $L | grep -iE 'anthropic.*(status|HTTP) ?[45][0-9][0-9]|[45][0-9][0-9].*anthropic' | grep -vE '\[tool\]|\[task-engine\]|\[initiative\]' | sed -E 's/sk-ant-[a-z0-9]+-[A-Za-z0-9_-]{20,}/<KEY-REDACTED>/g' | cut -c1-170 | head -4
echo "== broad 401-ish lines after 14:00 (count):"
grep -c '^\[2026-12-14T14:' $L
grep '^\[2026-12-14T14:' $L | grep -c 401
echo "ADHOC DONE"
