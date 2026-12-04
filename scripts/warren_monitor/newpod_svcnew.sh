echo "== $(date -u +%T) all services (status/restarts):"
curl -s -m 10 localhost:9999/status > /tmp/_st.json; python3 - <<'PY'
import json
d=json.load(open('/tmp/_st.json'))
def find(o):
    if isinstance(o,list) and o and isinstance(o[0],dict) and 'name' in o[0]: return o
    if isinstance(o,dict):
        vals=list(o.values())
        if vals and all(isinstance(v,dict) and 'status' in v for v in vals): return [dict(v,name=v.get('name',k)) for k,v in o.items()]
        for v in o.values():
            r=find(v)
            if r: return r
    return []
s=find(d); print("   total", len(s)); print("   "+", ".join(sorted(x['name'] for x in s)))
for x in s:
    if x.get('status')!='running' or x['name'] in ('warren','mediagen','trading_guardian','db_live','cftunnel'):
        print("   ", json.dumps({k:x.get(k) for k in ('name','status','pid','port','uptime_seconds','restart_count','last_exit_code')}))
PY
echo "== speaker_verify.log tail 2:"; tail -2 /root/supervisor/logs/speaker_verify.log | cut -c1-120
echo "== orphan speaker_verify 1251469: $(ps -o pid=,lstart=,args= -p 1251469 2>/dev/null | cut -c1-80 || echo gone) | 8896 owner: $(ss -ltnp 2>/dev/null | grep ':8896 ' | grep -oE 'pid=[0-9]+')"
echo "== mediagen 8899 owner: $(ss -ltnp 2>/dev/null | grep ':8899 ' | grep -oE 'pid=[0-9]+')"
echo "== SVCNEW DONE"
