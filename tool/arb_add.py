"""Merge new ARB entries (JSON object on stdin) into lib/l10n/app_<locale>.arb, keeping order. Usage: python tool/arb_add.py [locale] < new.json"""
import json, sys, collections, os
sys.stdin.reconfigure(encoding='utf-8')
loc = sys.argv[1] if len(sys.argv) > 1 else 'en'
path = f'lib/l10n/app_{loc}.arb'
data = json.load(open(path, encoding='utf-8'), object_pairs_hook=collections.OrderedDict) if os.path.exists(path) else collections.OrderedDict({'@@locale': loc})
new = json.load(sys.stdin, object_pairs_hook=collections.OrderedDict)
dups = [k for k in new if k in data and data[k] != new[k] and not k.startswith('@')]
data.update(new)
text = json.dumps(data, ensure_ascii=False, indent=2) + '\n'  # serialise fully before touching the file
with open(path + '.tmp', 'w', encoding='utf-8') as f:
    f.write(text)
os.replace(path + '.tmp', path)
print(f'{path}: +{len(new)} entries' + (f', overwrote {dups}' if dups else ''))
