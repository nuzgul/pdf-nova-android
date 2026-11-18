"""Top timeline events of a traced integration test (integration_test/baseline_test.dart with PDFNOVA_TRACE=true).

    python tool/perf/timeline_top.py build/integration_response_data.json [reportKey]

Prints, per thread, the events with the largest total duration (B/E pairs and complete "X" events), with their count
and the longest single occurrence: with debugProfileBuildsEnabled each widget build is one event, so the widgets that
rebuild during the scroll stand out.
"""
import json
import sys
from collections import defaultdict


def main():
    path = sys.argv[1]
    key = sys.argv[2] if len(sys.argv) > 2 else 'scroll_timeline'
    data = json.load(open(path, encoding='utf-8'))
    timeline = data[key] if key in data else data
    events = timeline.get('traceEvents', timeline)
    names = {}
    for e in events:
        if e.get('ph') == 'M' and e.get('name') == 'thread_name':
            names[e['tid']] = e['args']['name']
    total = defaultdict(float)
    count = defaultdict(int)
    longest = defaultdict(float)
    stacks = defaultdict(list)
    for e in sorted((e for e in events if 'ts' in e), key=lambda e: e['ts']):
        tid, ph = e.get('tid'), e.get('ph')
        if ph == 'X':
            k = (tid, e['name'])
            d = e.get('dur', 0) / 1000
        elif ph == 'B':
            stacks[tid].append(e)
            continue
        elif ph == 'E' and stacks[tid]:
            b = stacks[tid].pop()
            k = (tid, b['name'])
            d = (e['ts'] - b['ts']) / 1000
        else:
            continue
        total[k] += d
        count[k] += 1
        longest[k] = max(longest[k], d)
    by_thread = defaultdict(list)
    for (tid, name), t in total.items():
        by_thread[tid].append((t, name))
    for tid, items in by_thread.items():
        tname = names.get(tid, str(tid))
        if not any(s in tname.lower() for s in ('ui', 'raster', 'io', 'gpu')):
            continue
        print(f'== {tname}')
        for t, name in sorted(items, reverse=True)[:25]:
            k = (tid, name)
            print(f'{t:10.1f} ms  x{count[k]:<6} max {longest[k]:7.1f} ms  {name}')


if __name__ == '__main__':
    main()
