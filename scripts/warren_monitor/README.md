# Warren pod monitoring scripts

Read-only diagnostics run from the Claude session's periodic check-ins against the
RunPod pods that host Warren. Nothing here changes pod state except
`newpod_env_relink2.sh`, which relinks `/root/.env` to `/workspace/.env` only when
the two files are byte-identical.

- `podrun2.py <timeout_s> < script.sh` runs a bash script inside a fresh Jupyter
  terminal on a pod and prints its output. Env: `POD_ID`, `POD_TOKEN`
  (the Jupyter token), `PODTERM=new`. Needs `pip install websocket-client`.
  It sends a curl User-Agent because Cloudflare in front of the RunPod proxy
  rejects Python's default one (error 1010), and it deletes its terminal when done.
- `newpod_*.sh` run on the primary pod; `oldpod_volprobe.sh` on the old pod.
  They use the current UTC date, so no edits are needed day to day.
- Secrets are never printed: API keys are masked, `.env` values are hashed or
  masked, and the Anthropic key check only reports the HTTP status.
- `newpod_probeA.sh` (mount, fuse_watchdog, trading_guardian, backups, cgroup
  memory, credit refusals, Claude Code jobs) and `newpod_probeB.sh` (chat turns
  and costs, run_command freezes, heartbeat rounds, trading, gateway stability)
  are the per-check-in ad-hoc probes. Before each run set the marker `M=` (the
  previous probe time) in both, plus `ts>=` / `== FREEZES since` in probeB.sh and
  the `-newermt` of the "markers newer than M" line in probeA.sh.

### Check-in 462 (Dec 10)
- `newpod_probeB.sh`: the FREEZES grep now covers the whole day (`^\[2026-12-10T`); the old `(0[0-9]|1[0-9])` hour group missed freezes after 20:00 UTC.
- `newpod_capwatch.sh`: 40-s cap-watch sampler (cgroup memory/events/pressure, the heavy user process tree by comm + argv0 + arg COUNT only, local /health + backlog, ws lines per minute, freezes since a marker, per-turn last cost, guardian counts, the running CC job, then a 20-s re-sample). Marker times and pids inside are per-run values; edit before use. It never prints process arguments.

- 2026-12-10 21:5x UTC: mask.sed lines 58–59 blank an unclosed `SSE Chat [` channel name (left by a truncating cut) and the user text after `[DeviceAction] … for:`; newpod_capwatch463.sh / newpod_capwatch464.sh are the 463/464 follow-up samplers (argv0 + arg count only, .env variable names only).

- 465: mask.sed line 60 blanks `[outcome] …` lines (an outcomes-xfam result logged a project title with an address in the clear); newpod_probeB.sh excludes `[outcome]` from "anything new"; newpod_capwatch465.sh = the 465 follow-up sampler (env stat + key hash, refusal counts, guardian, hour counts, freezes since 22:00, memory tree argv0+nargs only, ws per minute, CC job status, cost tail). Run the old-pod probe with PODTERM=new: a persistent Jupyter terminal replays its scrollback on connect and the driver returns the previous run.

- 466/467: newpod_capwatch466.sh = the 466 follow-up sampler (per-hour heartbeat counts, refusal/outcome/notify counters, per-turn run_command counts, freezes since a marker, memory + the heavy user tree by argv0 + arg count only, ws per minute, CC jobs from job.json, guardian counts, mirror totals). newpod_probeB.sh's FREEZES block is now day-aware (full-timestamp cutoff, spans two calendar days across the 00:00 UTC roll); newpod_probeA.sh carries a second `-newermt` for the moving marker. Old-pod probe output: print only the `ls /workspace: N entries` count (an entry name carries a surname) — pipe through `sed -E 's/(ls \/workspace: [0-9]+ entries).*/\1/'`.
- 468: newpod_capwatch467.sh = the 467 follow-up sampler (orphan run_command grep check by pid/comm/nargs, per-hour Round/Running greps with the right log path). newpod_capwatch468.sh = the 468 follow-up (new-service attribution after a supervisor config reload by count-only greps, job outcome keys only, referent lines, ws lines per minute in one pass, rsync / tools-script ancestry by comm only). newpod_recheck468.sh = the cap-episode re-check (memory three times over 40 s, rsync ancestry + fd mount prefixes, job events keyword counts). newpod_fz468.sh = the live-freeze re-probe (local /health x4 + backlog + last log line). mask.sed line 61 blanks everything after `<path omitted>`; line 62 masks the numeric suffix of a tools/ script name. When printing tool-call lines by awk field, split $4 at '(' — the JSON args carry no spaces and a raw $4 leaks file names. newpod_probeA.sh's CC filter is Dec 11-only from 469 on; both probes carry the 01:33 markers.
- 469: newpod_capwatch469.sh = the 469 follow-up sampler (supervisor process age + read-only ast.parse + changed-line count vs the 1210 backup for the latent warren_supervisor.py edit; gcm run/cap timeline, orphan ppid-1 bash list, running-job table; argv0/argv1 extraction now flattens newlines in /proc/<pid>/cmdline before awk so a multi-line bash -c child cannot leak script fragments).
- 470: newpod_capwatch470.sh = the 470 follow-up sampler (followup469 + a read-only /proc/sys/vm/drop_caches knob read — Permission denied in this container, so a CC-job child's drop_caches write cannot succeed — the 390744 child tree and the user's survey2cad tree rss/etimes by pid/comm/argv0/nargs only; running-job list reduced to 341214 / 390744); probes rolled to the 03:24 marker.
- 471: newpod_capwatch471.sh = the 471 follow-up sampler (followup470 without the drop_caches read and the gone child tree; adds the ended-job exit.json fields, the supervisor's non-flapping lines of the day with a brain_network status read, the dream_nightly tail, a ≥60-s freeze list since the marker and the hour-04/05 heartbeat lines). newpod_dreamwatch471.sh / newpod_freezecheck471.sh / newpod_memback471.sh = the 470 live watch of the 04:00 dream_nightly run (40-s samples of local /health, backlog, the last log line cut to 60 chars, memory and pids; the gap list; heartbeat task lines; job.json fields; backup dirs) — the run completed its 5 rounds in 20 s with no freeze; newpod_memrecheck470.sh = the 470 memory re-check (three samples 45 s apart). Keep a pod script under about 5 minutes: an 11-minute loop was cut by a websocket reset. Probes rolled to the 05:00 marker.
- 472: newpod_capwatch472.sh = the 472 follow-up sampler (the 05:00 turn's freeze neighbourhood, the 05:27 turn's end, the running CC job, alive checks for the orphan pairs, cftunnel cancels per 10-min bucket, three memory samples 40 s apart); newpod_memrecheck472.sh = the 2–3 min re-check after the 05:45–05:46 cap touch (memory.current 47,547 MiB, 136 MiB headroom, max counter +877, oom_kill unchanged, every supervised service intact). Probes rolled to the 05:40 marker.
- 473: newpod_capwatch473.sh = the 473 follow-up sampler (newest-turn timeline, alive checks incl. the two scheduled-restart sleeper bashes, three memory samples with the biggest process's RSS, supervised-set check); newpod_oomblock473.sh = the OOM-victim block run after cgroup oom_kill rose 5 → 7 between 05:50 and 06:16 (counters incl. memory.events.local, the supervised set by pid, the CC job's tree, big processes, the scheduled-restart sleepers); newpod_restartprobe473.sh = the scheduled-restart probe (sleeper timers, the restart-window script's service names from services.json keys, timing tokens). Probes rolled to the 06:20 marker.
- 474: newpod_capwatch474.sh = the 474 follow-up sampler (followup473 rolled to the 06:20 marker, plus the restart-window service-name listing from services.json, the two scheduled-restart sleeper bashes and the scheduled_restart.log tail). Probes rolled to the 06:50 marker.
- Dec 14: newpod_keyexpiry1214.sh / newpod_keyexpiry1214b.sh = the key-expiry-warning probes (key rotation state of /workspace/.env vs the gateway process environ, /v1/models checks with each, the 13:33 UTC crash context, supervisor events since Dec 11, mount history); newpod_memrecheck1214.sh = the memory-cap re-check with fresh service baselines (the supervised set by pid/rc, heartbeat hours, turns, CC jobs, sleepers).
