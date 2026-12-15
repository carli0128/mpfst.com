echo "== CCDONE499 $(date -u +%T)"
python3 - <<'PY'
import json,os
p='/root/warren-gateway/cc_logs/cc_async_1797305507396.json'
try:
    j=json.load(open(p))
    ok=('status','state','exit_code','exitCode','exit','signal','cost','cost_usd','costUsd','budget','budget_usd','budgetUsd','timeout_min','timeoutMin','started','started_at','startedAt','finished','finished_at','finishedAt','ended_at','endedAt','duration','duration_s','durationMs','duration_ms','pid','background','review_score','score')
    out={}
    for k,v in j.items():
        if k in ok and (isinstance(v,(int,float,bool)) or (isinstance(v,str) and len(v)<40 and ' ' not in v)): out[k]=v
        elif isinstance(v,(int,float,bool)): out[k]=v
        else: out[k]='<omitted>'
    print('json keys:', out)
except Exception as e: print('json read failed', type(e).__name__)
try:
    idx=json.load(open('/root/warren-gateway/jobs/index.json'))
    items=idx if isinstance(idx,list) else idx.get('jobs',idx.values() if isinstance(idx,dict) else [])
    for it in (items if isinstance(items,list) else list(items)):
        if isinstance(it,dict) and '1797305507396' in json.dumps({k:v for k,v in it.items() if k in ('id','job_id','jobId')}):
            print('index entry:', {k:(v if (isinstance(v,(int,float,bool)) or (isinstance(v,str) and len(v)<40 and ' ' not in v)) else '<omitted>') for k,v in it.items() if k not in ('prompt','task','meta','error','cancelReason','summary','review','output','title')})
except Exception as e: print('index read failed', type(e).__name__)
PY
ls -l --time-style=+%H:%M:%S /root/warren-gateway/cc_logs/cc_async_1797305507396_output.txt | awk '{print "output.txt bytes",$5,"mtime",$6}'
grep -c . /root/warren-gateway/cc_logs/cc_async_1797305507396_output.txt | sed 's/^/output lines /'
grep -E 'cc_async_1797305507396' /root/supervisor/logs/warren.log | grep -E '^\[2026-12-15T0[56]' | grep -vE '\[tool\] Executing' | sed -E 's/<summary.*//; s/(delivered via native notification).*/\1/' | cut -c1-150 | tail -6
echo "== CCDONE499 DONE $(date -u +%T)"
