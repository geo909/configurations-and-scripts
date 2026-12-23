#!/bin/bash
# Rename the current workspace to "N: <b>N</b> · name " (number in $y_orange_l from i3/config).
# i3 needs the name to START with the number (else num = -1 and pinning breaks), so the
# leading "N:" is only there for i3: the bars use strip_workspace_numbers to hide it, which
# leaves " <b>N</b> · name  " (padded, bold number, pango markup).
# F-key workspaces ($wsf* in i3/config) show their key (F1, ...) as the bold label instead of N.
# An empty name resets it to "N: <b>N</b> ".

name=$(rofi -dmenu -p 'New name' -lines 0 -theme-str 'listview { enabled: false; }' </dev/null) || exit 0

python3 - "$name" <<'PY'
import html, json, subprocess, sys

name = sys.argv[1].strip()
ws = json.loads(subprocess.check_output(["i3-msg", "-t", "get_workspaces"]))
cur = next(w for w in ws if w["focused"])
n = cur["num"]
key = f"F{n - 10}" if 11 <= n <= 20 else n
label = f'{n}:  <span foreground="#ef8661"><b>{key}</b></span>'
if name:
    label += f" · {html.escape(name, quote=False)}"
label += "  "
# i3 command string: escape backslashes and double quotes
q = lambda s: '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'
subprocess.run(["i3-msg", f"rename workspace {q(cur['name'])} to {q(label)}"], check=True)
PY
