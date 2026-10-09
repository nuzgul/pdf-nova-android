# Round 10 perf: SurfaceFlinger frame timings + per-thread CPU while drawing shapes in Edit PDF (Shape tool open).
# Usage: python sf_shapes.py <label> <done_x> <done_y> [shapes]
# Each shape: 1.5 s `input swipe` (draw) -> 1.2 s wait (focus on the new shape: chrome slides away) -> tap Done -> 1.2 s.
import re, statistics, subprocess, sys, threading, time

A = ['adb', '-s', 'R5CX92TT0VB']
PKG = 'com.pdfnova.app.qa'
label, done_x, done_y = sys.argv[1], sys.argv[2], sys.argv[3]
SHAPES = [(250, 600, 500, 800), (600, 600, 850, 800), (250, 1000, 500, 1250), (600, 1000, 850, 1250)]
if len(sys.argv) > 4:
    SHAPES = SHAPES[: int(sys.argv[4])]


def sh(cmd):
    return subprocess.run(A + ['shell', cmd], capture_output=True).stdout.decode('utf-8', 'replace')


layer = next(l for l in sh('dumpsys SurfaceFlinger --list').splitlines() if 'SurfaceView[' + PKG in l and '(BLAST)' in l)
layer = re.search(r'(SurfaceView\[.*?\(BLAST\)#\d+)', layer).group(1) if 'RequestedLayerState' in layer else layer.strip()
# --latency wants the layer's name as dumpsys --list prints it in the legacy form: "<hash> SurfaceView[...](BLAST)#id"
legacy = re.search(r'RequestedLayerState\{(\w+ SurfaceView\[.*?\(BLAST\)#\d+)', next(l for l in sh('dumpsys SurfaceFlinger --list').splitlines() if 'SurfaceView[' + PKG in l and '(BLAST)' in l))
name = legacy.group(1) if legacy else layer
pid = sh('pidof ' + PKG).strip()
print('layer', name, 'pid', pid)

# uptime (CLOCK_BOOTTIME-like) -> CLOCK_MONOTONIC offset, from dumpsys power ("... (N ms ago)" values are uptimeMillis)
pw = sh('cat /proc/uptime; dumpsys power | grep -m1 mLastWakeTime')
up = float(pw.split()[0])
m = re.search(r'mLastWakeTime=(\d+) \((\d+) ms ago\)', pw)
mono_now = (int(m.group(1)) + int(m.group(2))) / 1000
offset = up - mono_now


def uptime():
    return float(sh('cat /proc/uptime').split()[0]) - offset  # ~CLOCK_MONOTONIC seconds


def threads():
    out = {}
    for line in sh(f'cat /proc/{pid}/task/*/stat').splitlines():
        mm = re.match(r'(\d+) \((.*)\) (.*)', line)
        if not mm:
            continue
        f = mm.group(3).split()
        out[mm.group(1)] = (mm.group(2), int(f[11]) + int(f[12]))  # utime + stime, clock ticks (10 ms)
    return out


samples = []
stop = False


def sampler():
    while not stop:
        samples.append(sh(f"dumpsys SurfaceFlinger --latency '{name}'"))
        time.sleep(0.25)


th = threading.Thread(target=sampler)
th.start()
time.sleep(1.0)
marks = []  # (phase, shape, t0, t1, cpu delta per thread name)


last = []


def phase(kind, i, action, wait):
    if not last:
        last.append((threads(), uptime()))
    s0, t0 = last[-1]
    action()
    if wait:
        time.sleep(wait)
    t1 = uptime()
    s1 = threads()
    last.append((s1, t1))
    cpu = {}
    for tid, (comm, ticks) in s1.items():
        d = ticks - s0.get(tid, (comm, ticks))[1]
        if d:
            cpu[comm] = cpu.get(comm, 0) + d
    marks.append((kind, i, t0, t1, cpu))


for i, (x1, y1, x2, y2) in enumerate(SHAPES):
    phase('draw', i, lambda: sh(f'input swipe {x1} {y1} {x2} {y2} 1500'), 0)
    phase('focus', i, lambda: None, 1.2)
    phase('done', i, lambda: sh(f'input tap {done_x} {done_y}'), 1.2)
time.sleep(0.6)
stop = True
th.join()

frames, periods = set(), []
for s in samples:
    lines = s.strip().splitlines()
    if not lines:
        continue
    periods.append(int(lines[0]))
    for l in lines[1:]:
        p = l.split()
        if len(p) == 3 and p[1] not in ('0', '9223372036854775807'):
            frames.add(int(p[1]))
frames = sorted(frames)


def stats(t0, t1):
    fs = [f for f in frames if t0 * 1e9 <= f <= t1 * 1e9]
    iv = [(b - a) / 1e6 for a, b in zip(fs, fs[1:]) if (b - a) / 1e6 < 250]
    if len(iv) < 2:
        return f'frames={len(fs)}'
    q = statistics.quantiles(iv, n=100)
    jank = sum(1 for v in iv if v > 12.5)
    return f'frames={len(fs)} janky(>12.5ms)={jank} ({100 * jank / len(iv):.1f}%) p50={statistics.median(iv):.1f} p90={q[89]:.1f} p99={q[98]:.1f} max={max(iv):.1f}'


out = [f'# {label}  layer periods seen (ns): ' + ', '.join(f'{p}x{periods.count(p)}' for p in sorted(set(periods)))]
agg = {}
for kind, i, t0, t1, cpu in marks:
    top = ' '.join(f'{k}={v * 10}ms' for k, v in sorted(cpu.items(), key=lambda kv: -kv[1])[:4])
    out.append(f'{kind}#{i} {t1 - t0:.2f}s {stats(t0 + (0.03 if kind == "draw" else 0), t1)} | cpu {top}')
    agg.setdefault(kind, []).append((t0, t1))
for kind, ws in agg.items():
    fs_iv = []
    for t0, t1 in ws:
        fs = [f for f in frames if t0 * 1e9 <= f <= t1 * 1e9]
        fs_iv += [(b - a) / 1e6 for a, b in zip(fs, fs[1:]) if (b - a) / 1e6 < 250]
    if len(fs_iv) > 2:
        q = statistics.quantiles(fs_iv, n=100)
        jank = sum(1 for v in fs_iv if v > 12.5)
        out.append(f'ALL {kind}: intervals={len(fs_iv)} janky={jank} ({100 * jank / len(fs_iv):.1f}%) p50={statistics.median(fs_iv):.1f} p90={q[89]:.1f} p95={q[94]:.1f} p99={q[98]:.1f} max={max(fs_iv):.1f}')
print('\n'.join(out))
with open(f'sf_{label}.txt', 'w', encoding='utf-8') as f:
    f.write('\n'.join(out) + '\n')
import json
with open(f'sf_{label}.json', 'w') as f:
    json.dump({'frames': frames, 'marks': [(k, i, t0, t1) for k, i, t0, t1, _ in marks]}, f)
