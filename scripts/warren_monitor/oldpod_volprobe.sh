echo "== date: $(date -u) uptime: $(cut -d. -f1 /proc/uptime)s"
echo "== runpod env:"; env | grep -E '^RUNPOD_(DC_ID|GPU_NAME|POD_ID)=' | sort
echo "== mount: $(grep ' /workspace ' /proc/mounts | cut -c1-100)"
echo "== df: $(df -h /workspace | tail -1)"
echo "== ls /workspace: $(ls /workspace | wc -l) entries; first 8: $(ls /workspace | head -8 | tr '\n' ' ')"
echo "== key files:"; for f in /workspace/warren_boot.sh /workspace/warren_recover.sh /workspace/warren-gateway/warren_gateway.mjs /workspace/warren_bulk_serve.py; do [ -e $f ] && echo "present $f" || echo "MISSING $f"; done
echo "== newest backups: $(ls -t /workspace/warren-backups 2>/dev/null | head -3 | tr '\n' ' ')"
echo "== lhc_data entries: $(ls /workspace/lhc_data 2>/dev/null | wc -l)"
echo "== bulk pieces: $(ls /workspace/_xfer/bulk 2>/dev/null | wc -l) in /workspace/_xfer/bulk | _xfer entries: $(ls /workspace/_xfer 2>/dev/null | wc -l)"
echo "== small read test: $(timeout 20 head -c 1024 /workspace/warren_boot.sh | wc -c) bytes"
echo "== warren processes:"; pgrep -af 'warren_gateway|warren_supervisor|cloudflared' | cut -c1-100
echo "== container disk: $(df -h / | tail -1)"
echo "== PROBE DONE"
