M="[2026-12-06T09:19"
L=/root/supervisor/logs/warren.log
A() { awk -v m="$M" '/^\[20[0-9][0-9]-/ && !f && substr($0,1,length(m))>=m{f=1} f' $L; }
echo "== $(date -u +%H:%M:%S) lines since $M by tag (top 25):"; A | grep -oE '^\[[^]]+\] \[[a-zA-Z_-]+\]' | awk '{print $2}' | sort | uniq -c | sort -rn | head -25 | tr '\n' ' '; echo
echo "== non-routine lines since $M (secrets filtered):"; A | grep -vE '\[heartbeat\] (Running:|\[[a-z_]+\] (Round|Toolset))|\[tool\] Executing|\[consciousness\]|\[notify\] SSE client|\[office\] Network OK|\[field\] widget|\[identity\]|EPERM|copyFileSync|ModuleJob|ModuleLoader|asyncRunEntry|archive_memory|MEMORY archive|\[brain\]|\[cost\]|\[digest\]|\[refresh\]|\[ws\] WebSocket|sk-ant|ASC_|^\s*$' | cut -c1-170 | tail -60
echo "== NEWLINES DONE"
