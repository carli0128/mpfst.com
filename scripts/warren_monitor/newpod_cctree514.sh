echo "== CCTREE514 $(date -u +%T)"
for p in 1650707 1650713 1677546 1677547 1677548 1666414 1666436 1666437 1637009 1637010 1618793 1618795 1642701 1645313; do
  if [ -d /proc/$p ]; then n=$(tr '\0' '\n' < /proc/$p/cmdline | wc -l); echo "$(ps -o pid=,ppid=,rss=,etimes=,comm= -p $p) nargs=$n"; else echo "$p gone"; fi
done
echo "-- ancestry of 1677546 (comm only):"
p=1677546; i=0; while [ -n "$p" ] && [ "$p" != "1" ] && [ "$p" != "0" ] && [ -d /proc/$p ] && [ $i -lt 8 ]; do echo "  $p $(ps -o comm= -p $p) ppid=$(ps -o ppid= -p $p | tr -d ' ')"; p=$(ps -o ppid= -p $p | tr -d ' '); i=$((i+1)); done
desc(){ ps -eo pid=,ppid=,rss=,etimes=,comm= | awk -v r=$1 'BEGIN{keep[r]=1} {pid[NR]=$1; pp[NR]=$2; line[NR]=$0} END{ch=1; while(ch){ch=0; for(i=1;i<=NR;i++){ if(!(pid[i] in keep) && (pp[i] in keep)){keep[pid[i]]=1; ch=1}}} for(i=1;i<=NR;i++) if((pid[i] in keep) && pid[i]!=r) print line[i]}'; }
echo "-- descendants of claude 1650713 (pid ppid rss etimes comm):"; desc 1650713 | head -30
echo "-- descendants of guardian 1666414 (pid ppid rss etimes comm):"; desc 1666414 | head -30
echo "-- descendants of capture 1666436: count $(desc 1666436 | wc -l) rss total kB $(desc 1666436 | awk '{s+=$3} END{print s+0}')"
echo "-- procs: gia_draft.py $(pgrep -fc 'gia_draft.py') run_tests.py $(pgrep -fc 'run_tests.py') inventory.py $(pgrep -fc 'inventory.py') merge_relink.py $(pgrep -fc 'merge_relink.py') python3 -W $(pgrep -fc 'python3 -W')"
echo "-- memory: $(awk '{printf "%d MiB", $1/1048576}' /sys/fs/cgroup/memory.current) | $(grep -E '^max|^oom_kill ' /sys/fs/cgroup/memory.events | tr '\n' ' ') | pids $(cat /sys/fs/cgroup/pids.current)"
echo "-- CC job: $(python3 -c "import json;j=json.load(open('/root/warren-gateway/jobs/cc_async_1797357213334/job.json'));print(j.get('status'),'hb',j.get('heartbeatAt'),'dl',j.get('deadlineAt'),'pid',j.get('pid'))" 2>&1 | cut -c1-140)"
echo "-- steps job: $(python3 -c "import json;j=json.load(open('/root/warren-gateway/jobs/steps_mxorfov9/job.json'));print(j.get('status'),'fin',j.get('finishedAt'),j.get('completedAt'),'ok',j.get('success'),'verify',type(j.get('verify')).__name__)" 2>&1 | cut -c1-160)"
echo "-- index entries: $(python3 -c "import json;print(len(json.load(open('/root/warren-gateway/jobs/index.json'))))" 2>&1 | cut -c1-40)"
echo "-- local: $(curl -s -o /dev/null -w '%{http_code} %{time_total}' -m 5 http://127.0.0.1:18789/health)"
echo "== CCTREE514 DONE $(date -u +%T)"
