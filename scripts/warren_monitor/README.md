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
