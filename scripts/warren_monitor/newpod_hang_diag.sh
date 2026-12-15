F=/root/warren-gateway/warren_tools_gia.mjs; G=/root/warren-gateway
BL="s/'[^']{24,}'/'…'/g; s/\"[^\"]{24,}\"/\"…\"/g; s/\`[^\`]{24,}\`/\`…\`/g"
echo "== HANG4 $(date -u +%T)"
echo "-- SUFFIXES / pattern constants:"; grep -nE '^\s*const (SUFFIXES|projPatterns|addrPrefixRe|addrRe|PROJ|ADDR)[A-Za-z_]* ?=' $F | sed -E "$BL" | cut -c1-170 | head -6
echo "-- lines 319-336 (strategy 1):"; sed -n '319,336p' $F | nl -ba -v 319 | sed -E "$BL" | cut -c1-170
echo "-- lines 349-353 (strategy 2 regex):"; sed -n '349,353p' $F | nl -ba -v 349 | sed -E "$BL" | cut -c1-170
echo "-- lines 362-377 (strategy 3 prefix loop):"; sed -n '362,377p' $F | nl -ba -v 362 | sed -E "$BL" | cut -c1-170
echo "-- _allCards def + loops:"; n=$(grep -n 'async function _allCards' $F | head -1 | cut -d: -f1); echo "  def @$n"; sed -n "${n},$((n+25))p" $F | nl -ba -v $n | grep -E 'while|for \(|fetch|limit|before|await|return' | sed -E "$BL" | cut -c1-150 | head -10
echo "-- stale running sub-agent jobs (dir listing names only):"; for j in agent_1797366532711_dfe245 agent_1797366532665_8bff23; do echo "  $j: $(ls $G/jobs/$j 2>/dev/null | tr '\n' ' ') | status $(python3 -c "import json;d=json.load(open('$G/jobs/$j/job.json'));print(d.get('status'),d.get('kind'),'rounds',d.get('rounds'),'resumes',d.get('resumes'))" 2>&1 | cut -c1-80)"; done
echo "-- the 21:35 agent: $(python3 -c "import json;d=json.load(open('$G/jobs/agent_1797370498666_8e5242/job.json'));print(d.get('status'),d.get('kind'),'rounds',d.get('rounds'),'resumes',d.get('resumes'),'parent',str(d.get('parentJob') or d.get('parent') or '')[:40])" 2>&1 | cut -c1-120)"
echo "-- cancel mechanism: $(grep -nE 'cancel_job|cancel\.json|\.cancel\b|cancelRequested' $G/warren_jobs.mjs 2>/dev/null | sed -E "$BL" | cut -c1-110 | head -4 | paste -sd'|')"; ls $G/*.mjs | grep -iE 'job' | head -3
echo "-- node: $(ps -o pid=,stat=,etimes=,rss= -p 1750916) local $(curl -s -o /dev/null -w '%{http_code}' -m 3 http://127.0.0.1:18789/health) | supervisor warren after 21:31:48: $(awk '$0 > "[2026-12-15 21:31:49]"' /root/supervisor/logs/supervisor.log | grep '\[warren\]' | tail -2 | cut -c1-70 | paste -sd'|')"
echo "== HANG4 DONE $(date -u +%T)"
