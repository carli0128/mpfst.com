cd /root/warren-gateway/memories/dreams
echo "== $(date -u +%H:%M:%S) dream history: DREAM summary lines (last 10) from _log.txt:"; grep -hE '\] DREAM 2026-' _log.txt 2>/dev/null | tail -10 | cut -c1-200
echo "== applied vs not applied counts in _log.txt:"; echo "applied: $(grep -cE 'APPLIED|applied MEMORY|wrote MEMORY' _log.txt 2>/dev/null) | NOT APPLIED: $(grep -c 'NOT APPLIED' _log.txt 2>/dev/null) | SKIP: $(grep -c 'SKIP' _log.txt 2>/dev/null)"
echo "== _state.json:"; head -c 500 _state.json 2>/dev/null | tr -d '\n' | cut -c1-500; echo
echo "== DREAMHIST DONE"
