"""Add strings for every locale at once.
Usage: PYTHONUTF8=1 python tool/l10n_add.py batch.json
batch.json = {"en": {...incl. "@key" metadata...}, "fr": {...}, "ar": {...}, ...}
English goes into lib/l10n/app_en.arb; other locales into tool/l10n/<loc>_extra.json (merged by l10n_check.py)."""
import json, sys, collections, os
batch = json.load(open(sys.argv[1], encoding='utf-8'), object_pairs_hook=collections.OrderedDict)
def merge(path, new, locale=None):
    data = json.load(open(path, encoding='utf-8'), object_pairs_hook=collections.OrderedDict) if os.path.exists(path) else collections.OrderedDict()
    data.update(new)
    tmp = path + '.tmp'
    open(tmp, 'w', encoding='utf-8').write(json.dumps(data, ensure_ascii=False, indent=1) + '\n')
    os.replace(tmp, path)
merge('lib/l10n/app_en.arb', batch.pop('en'))
for loc, strings in batch.items():
    merge(f'tool/l10n/{loc}_extra.json', strings)
print('ok', list(batch))
