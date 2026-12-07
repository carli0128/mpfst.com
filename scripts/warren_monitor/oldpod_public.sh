echo "== $(date -u +%H:%M:%S) old pod /root/public:"
ls -la /root/public 2>&1 | head -12 | cut -c1-110
du -sh /root/public 2>/dev/null
echo "== old pod /root dirs:"; ls -d /root/*/ 2>/dev/null | tr '\n' ' '; echo
echo "== OLDPUBLIC DONE"
