python3 - <<'PY'
import json,os,re
def show(d):
    for k,v in d.items():
        if isinstance(v,(int,float,bool)) or v is None: print('  %s=%s'%(k,v)); continue
        if isinstance(v,str):
            if re.search(r'(prompt|task|meta|error|reason|summary|title|text|note|cmd|command|args|desc|output|result)',k,re.I): print('  %s=<str %d chars omitted>'%(k,len(v))); continue
            if len(v)<=40 and ' ' not in v: print('  %s=%s'%(k,v))
            else: print('  %s=<str %d chars omitted>'%(k,len(v)))
            continue
        if isinstance(v,list): print('  %s=<list %d>'%(k,len(v))); continue
        if isinstance(v,dict): print('  %s=<dict keys %s>'%(k,','.join(list(v.keys())[:12]))); continue
for d in ['/root/warren-gateway/jobs/steps_mxorfov9','/root/warren-gateway/jobs/cc_async_1797342696646']:
    p=os.path.join(d,'job.json'); print('==',os.path.basename(d),'exists' if os.path.exists(p) else 'MISSING')
    if not os.path.exists(p): continue
    try: j=json.load(open(p))
    except Exception as e: print('  json error',type(e).__name__); continue
    show(j)
    try: print('  files:', ' '.join(sorted(os.listdir(d)))[:220])
    except Exception as e: print('  ls error',type(e).__name__)
    ev=os.path.join(d,'events.jsonl')
    if os.path.exists(ev):
        lines=open(ev).read().splitlines(); print('  events:',len(lines))
        for ln in lines[-3:]:
            try: e=json.loads(ln); print('   ',{k:v for k,v in e.items() if k in ('ts','type','step','status','event','time','at','kind','index','n','rounds') and (not isinstance(v,str) or len(v)<=40)})
            except Exception: print('    <unparsed>')
print('== index')
idx=json.load(open('/root/warren-gateway/jobs/index.json'))
items = idx if isinstance(idx,list) else (idx.get('jobs') or idx)
seq = items.items() if isinstance(items,dict) else enumerate(items)
for k,e in seq:
    s=json.dumps(e)+str(k)
    if 'mxorfov9' in s or '1797342696646' in s:
        print(' --',k if isinstance(items,dict) else 'entry'); show(e if isinstance(e,dict) else {'v':e})
PY
echo "== claude -p alive:"; pgrep -c -f 'claude -p'; ps -o pid=,ppid=,etimes=,rss=,comm= -p 1503752,1503758 2>/dev/null
echo "== drafting_board children now: $(pgrep -fc 'drafting_board.py --child')  parent(s): $(pgrep -f 'drafting_board.py --child' | head -1 | xargs -r -I{} sh -c 'ps -o ppid= -p {} | xargs -r -I@ ps -o pid=,etimes=,comm= -p @')"
echo "== 1531237: $(ps -o pid=,ppid=,etimes=,rss=,comm= -p 1531237 2>/dev/null || echo gone) ppid comm: $(ps -o ppid= -p 1531237 2>/dev/null | xargs -r -I@ ps -o pid=,etimes=,comm= -p @)"
echo "== gia_draft parents: $(pgrep -f 'gia_draft.py' | tr '\n' ' ')"
echo CCJOB DONE
