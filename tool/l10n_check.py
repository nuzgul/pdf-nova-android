"""Merge tool/l10n/<loc>_*.json into lib/l10n/app_<loc>.arb and check keys/placeholders against app_en.arb.
Usage: PYTHONUTF8=1 python tool/l10n_check.py fr ar es de it"""
import json, re, sys, glob, os, collections
en = json.load(open('lib/l10n/app_en.arb', encoding='utf-8'))
keys = [k for k in en if not k.startswith('@')]


def expected(k):
    """Placeholders a translation must keep: those declared in the English metadata, else simple {name} ones."""
    meta = en.get('@' + k, {}).get('placeholders')
    return set(meta) if meta else set(re.findall(r'\{(\w+)\}', en[k]))


def present(s):
    """Names used as {name} or as the argument of {name, plural|select, ...} (option bodies are ignored)."""
    return set(re.findall(r'\{(\w+)\s*[,}]', s))


ok = True
for loc in sys.argv[1:]:
    out = collections.OrderedDict({'@@locale': loc})
    for f in sorted(glob.glob(f'tool/l10n/{loc}_*.json')):
        out.update(json.load(open(f, encoding='utf-8')))
    missing = [k for k in keys if k not in out]
    extra = [k for k in out if k != '@@locale' and k not in en]
    bad = [k for k in keys if k in out and not expected(k) <= present(out[k])]
    print(f'{loc}: {len(out) - 1} strings, missing {len(missing)}, extra {extra}, placeholder mismatches {bad}')
    if missing: print('  missing:', missing[:40])
    ok &= not (missing or extra or bad)
    ordered = collections.OrderedDict({'@@locale': loc, **{k: out[k] for k in keys if k in out}})
    path = f'lib/l10n/app_{loc}.arb'
    open(path + '.tmp', 'w', encoding='utf-8').write(json.dumps(ordered, ensure_ascii=False, indent=2) + '\n')
    os.replace(path + '.tmp', path)
sys.exit(0 if ok else 1)
