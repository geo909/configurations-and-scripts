"""Shared reader for the user atop recording (atop-user.service), used by cpu-offenders and
cpu-5s-samples.

samples(window_min) returns (samples, interval, ncpu): samples maps each sample's epoch to
{program name: CPU as % of the whole machine, summed over all processes with that name}.
atop only offers per-program grouping as an interactive key, not as parseable output, so
this parses `atop -P PRC`.
"""
import glob, os, re, subprocess, sys, time
from collections import defaultdict

# PRC host epoch date time interval pid (name) state hertz utime stime ...
# name is non-greedy: later fields contain an empty "()" that a greedy match would swallow
_rx = re.compile(r"^PRC \S+ (\d+) \S+ \S+ (\d+) \d+ \((.*?)\) [A-Z] (\d+) (\d+) (\d+)")


def samples(window_min):
    logs = sorted(glob.glob(os.path.expanduser("~/.local/share/atop/atop_*.raw")))
    if not logs:
        sys.exit("no atop log")
    start = time.strftime("%H:%M", time.localtime(time.time() - window_min * 60))
    out = subprocess.run(["atop", "-r", logs[-1], "-b", start, "-P", "PRC"],
                         capture_output=True, text=True).stdout
    ncpu = os.cpu_count() or 1
    by_epoch = defaultdict(lambda: defaultdict(float))
    interval = 0
    for line in out.splitlines():
        m = _rx.match(line)
        if not m:
            continue
        epoch, itv, name = int(m[1]), int(m[2]) or 1, m[3]
        hz, ut, st = int(m[4]) or 100, int(m[5]), int(m[6])
        interval = itv
        by_epoch[epoch][name] += (ut + st) / hz / itv * 100 / ncpu
    if not by_epoch:
        sys.exit("no samples yet")
    return by_epoch, interval, ncpu
