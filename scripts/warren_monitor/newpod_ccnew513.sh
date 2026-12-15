echo "== CCNEW513 $(date -u +%T)"
python3 - <<'PY'
import json,os,re,glob,time
def show(d):
    for k,v in d.items():
        if isinstance(v,(int,float,bool)) or v is None: print('  %s=%s'%(k,v)); continue
        if isinstance(v,str):
            if re.search(r'(prompt|task|meta|error|reason|summary|title|text|note|cmd|command|args|desc|output|result|session|cwd|path|dir)',k,re.I): print('  %s=<str %d chars omitted>'%(k,len(v))); continue
            if len(v)<=40 and ' ' not in v: print('  %s=%s'%(k,v))
            else: print('  %s=<str %d chars omitted>'%(k,len(v)))
            continue
        if isinstance(v,list): print('  %s=<list %d>'%(k,len(v))); continue
        if isinstance(v,dict): print('  %s=<dict keys %s>'%(k,','.join(list(v.keys())[:12]))); continue
ds=sorted(glob.glob('/root/warren-gateway/jobs/cc_async_*'),key=os.path.getmtime)[-2:]
for d in ds:
    p=os.path.join(d,'job.json'); print('==',os.path.basename(d),time.strftime('%H:%M:%S',time.gmtime(os.path.getmtime(d))),'exists' if os.path.exists(p) else 'MISSING')
    if not os.path.exists(p): continue
    try: j=json.load(open(p))
    except Exception as e: print('  json error',type(e).__name__); continue
    show(j)
    ev=os.path.join(d,'events.jsonl')
    if os.path.exists(ev):
        lines=open(ev).read().splitlines(); print('  events:',len(lines))
        for ln in lines[-2:]:
            try: e=json.loads(ln); print('   ',{k:v for k,v in e.items() if k in ('ts','type','status','event','time','at','kind') and (not isinstance(v,str) or len(v)<=40)})
            except Exception: print('    <unparsed>')
PY
echo "== job_wrap / claude procs (pid ppid etimes rss comm):"; for p in $(pgrep -f 'job_wrap.sh' ; pgrep -x claude); do ps -o pid=,ppid=,etimes=,rss=,comm= -p $p; done
echo "== children of node 727386:"; ps -o pid=,etimes=,comm= --ppid 727386
echo "== claude children:"; for c in $(pgrep -x claude); do ps -o pid=,ppid=,etimes=,rss=,comm= --ppid $c; done
echo "== cc_logs newest 2 (mtime size name):"; ls -lt --time-style=+%H:%M:%S /root/warren-gateway/cc_logs/*.json 2>/dev/null | head -2 | awk '{print $6,$5,$7}' | sed 's#.*/##'
echo "== dispatch lines (masked):"; grep -E '\[cc_async\].*started detached|\[CC\] claude_code dispatched' /root/supervisor/logs/warren.log | tail -2 | sed -E 's/session [0-9a-f]+/session <id>/; s/(budget \$[0-9]+).*/\1 <rest omitted>/'
echo "== CCNEW513 DONE $(date -u +%T)"
