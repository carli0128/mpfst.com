echo "== CCDONE500 $(date -u +%T)"
python3 - <<'PY'
import json
p='/root/warren-gateway/cc_logs/cc_async_1797305507396.json'
j=json.load(open(p))
print('cost-ish fields:', {k:j.get(k) for k in ('status','exitCode','success','duration','cost','costUsd','cost_usd','totalCost','total_cost_usd','budget','budgetUsd','budget_usd','numTurns','num_turns')})
print('json key names:', sorted(j.keys()))
idx=json.load(open('/root/warren-gateway/jobs/index.json'))
ents=idx if isinstance(idx,list) else idx.get('jobs', idx.get('entries', []))
for e in ents:
    if isinstance(e,dict) and e.get('id')=='cc_async_1797305507396':
        print('index entry fields:', {k:e.get(k) for k in ('id','kind','status','channel','pid','cost','costUsd','exitCode','createdAt','startedAt','finishedAt','durationMs','duration')})
        print('index entry key names:', sorted(e.keys()))
PY
echo "== CCDONE500 DONE $(date -u +%T)"
