echo "== $(date -u +%T) env files:"; for f in /root/.env /workspace/.env; do echo "   $f: $(stat -c '%F %s bytes %y' $f | cut -c1-60) $( [ -L $f ] && echo "-> $(readlink $f)")"; done
if [ -L /root/.env ]; then echo "== /root/.env is already a symlink — nothing to do"; else
  cmp -s /root/.env /workspace/.env && echo "== identical? yes" || echo "== identical? NO"
  echo "== key names only in /root/.env: $(comm -23 <(grep -oE '^[A-Z_]+=' /root/.env | sort -u) <(grep -oE '^[A-Z_]+=' /workspace/.env | sort -u) | tr '\n' ' ')"
  echo "== key names only in /workspace/.env: $(comm -13 <(grep -oE '^[A-Z_]+=' /root/.env | sort -u) <(grep -oE '^[A-Z_]+=' /workspace/.env | sort -u) | tr '\n' ' ')"
  h() { sed -nE 's/^([A-Z_]+)=(.*)$/\1 \2/p' "$1" | while read -r k v; do echo "$k $(printf %s "$v" | md5sum | cut -c1-8)"; done | sort; }
  echo "== keys with differing values (names only): $(join <(h /root/.env) <(h /workspace/.env) | awk '$2!=$3{print $1}' | tr '\n' ' ')"
  echo "== key counts: root=$(grep -cE '^[A-Z_]+=' /root/.env) workspace=$(grep -cE '^[A-Z_]+=' /workspace/.env)"
  if cmp -s /root/.env /workspace/.env; then ln -sfn /workspace/.env /root/.env && echo "== RELINKED: /root/.env -> $(readlink /root/.env)"; else echo "== NOT relinked (files differ) — report the key names above"; fi
fi
echo "== .env edits today by Warren (values masked):"; grep -E "^\[$(date -u +%Y-%m-%d)" /root/supervisor/logs/warren.log | grep '\[tool\]' | grep -E '/root/\.env|/workspace/\.env' | sed -E 's/=[^ "\\]+/=***/g' | cut -c1-200 | tail -6
echo "== ENVRELINK DONE"
