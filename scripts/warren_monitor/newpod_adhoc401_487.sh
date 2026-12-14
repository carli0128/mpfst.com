echo "== 401 classification, lines stamped 20:xx-21:xx ($(date -u +%T))"
A=$(grep -E '^\[2026-12-14T2[01]' /root/supervisor/logs/warren.log | grep -c '401')
B=$(grep -E '^\[2026-12-14T2[01]' /root/supervisor/logs/warren.log | grep -E '(^|[^0-9])401([^0-9]|$)' | wc -l)
C=$(grep -E '^\[2026-12-14T2[01]' /root/supervisor/logs/warren.log | grep -ciE 'HTTP 401|status 401|401 Unauthorized|authentication_error|invalid x-api-key')
echo "lines containing 401: $A | standalone 401 token: $B | strict auth: $C"
grep -E '^\[2026-12-14T2[01]' /root/supervisor/logs/warren.log | grep -E '(^|[^0-9])401([^0-9]|$)' | head -3 | cut -c1-70
echo "all-log plain 401 count: $(grep -c 401 /root/supervisor/logs/warren.log) | all-log strict: $(grep -ciE 'HTTP 401|status 401|401 Unauthorized|authentication_error|invalid x-api-key' /root/supervisor/logs/warren.log)"
echo "== ADHOC401 DONE"
