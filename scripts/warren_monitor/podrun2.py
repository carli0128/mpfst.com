#!/usr/bin/env python3
"""podrun2.py <timeout_s> < script.sh
Runs a bash script inside a fresh Jupyter terminal on a RunPod pod and prints its output.
Env: POD_ID, POD_TOKEN, PODTERM (new = create a terminal and delete it afterwards)."""
import os, sys, json, time, re
import urllib.request
import websocket

POD = os.environ['POD_ID']; TOK = os.environ['POD_TOKEN']
timeout = float(sys.argv[1]) if len(sys.argv) > 1 else 180
base = f"https://{POD}-8888.proxy.runpod.net"
UA = "curl/8.5.0"  # Cloudflare (RunPod proxy) returns 1010 for the Python-urllib / websocket-client user agents
hdr = {"Authorization": f"token {TOK}", "Content-Type": "application/json", "User-Agent": UA}
import http.cookiejar
cj = http.cookiejar.CookieJar()
opener = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(cj))
xsrf = None
def api(method, path, data=None):
    global xsrf
    if xsrf is None:
        try:
            opener.open(urllib.request.Request(f"{base}/tree?token={TOK}", headers={"Authorization": f"token {TOK}", "User-Agent": UA}), timeout=60).read()
        except Exception:
            pass
        xsrf = next((c.value for c in cj if c.name == "_xsrf"), "")
    h = dict(hdr)
    if xsrf: h["X-XSRFToken"] = xsrf
    sep = "&" if "?" in path else "?"
    req = urllib.request.Request(f"{base}{path}{sep}token={TOK}", data=(json.dumps(data if data is not None else {}).encode() if method in ("POST","PUT") else None), method=method, headers=h)
    with opener.open(req, timeout=60) as r:
        body = r.read()
        return json.loads(body) if body else None

script = sys.stdin.read()
term = os.environ.get('PODTERM', 'new')
name = api('POST', '/api/terminals')['name'] if term == 'new' else term
ws = websocket.create_connection(f"wss://{POD}-8888.proxy.runpod.net/terminals/websocket/{name}?token={TOK}",
                                 timeout=30, header=[f"Authorization: token {TOK}", f"User-Agent: {UA}"])
ws.send(json.dumps(["set_size", 60, 500]))
START, DONE = "__PODRUN_START__", "__PODRUN_DONE__"
# the typed text spells the sentinels with "" so the command echo never matches the printed sentinel
payload = ("stty -echo 2>/dev/null; PS1=''; PS2=''; export PAGER=cat TERM=dumb; echo __PODRUN_ST\"\"ART__\n"
           "bash -s <<'__PODRUN_EOF__' 2>&1\n" + script.rstrip('\n') + "\n__PODRUN_EOF__\n"
           "echo __PODRUN_DO\"\"NE__ rc=$?\n")
time.sleep(0.5)
ws.send(json.dumps(["stdin", payload]))
buf = ""; t0 = time.time(); ws.settimeout(5); timed_out = True
while time.time() - t0 < timeout:
    try:
        m = ws.recv()
    except websocket.WebSocketTimeoutException:
        continue
    except Exception as e:
        buf += f"\n[podrun ws error: {e}]"; timed_out = False; break
    try:
        arr = json.loads(m)
    except Exception:
        continue
    if isinstance(arr, list) and arr and arr[0] == 'stdout':
        buf += arr[1]
        if DONE in buf.split(START, 1)[-1]:
            timed_out = False; break
if timed_out:
    buf += "\n[podrun timeout after %ds]" % timeout
try:
    ws.send(json.dumps(["disconnect", 1])); ws.close()
except Exception:
    pass
if term == 'new':
    try: api('DELETE', f'/api/terminals/{name}')
    except Exception: pass
ansi = re.compile(r'\x1b\[[0-9;?]*[A-Za-z]|\x1b\][^\x07]*\x07|\x1b[()][A-Za-z0-9]|\x1b[=>]')
out = ansi.sub('', buf).replace('\r', '')
if START in out: out = out.split(START, 1)[1]
if DONE in out: out = out.split(DONE, 1)[0]
sys.stdout.write(out.lstrip('\n')); sys.stdout.flush()
