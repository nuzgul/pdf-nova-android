#!/usr/bin/env python3
"""Which tests to run: only what never passed, changed, or depends on something changed since its last confirmed pass
(owner, round 8: never rerun what is tested and confirmed; never skip what is affected).

  python tool/affected_tests.py <commit> [--why]  host test files to run if every test passed at <commit>
  python tool/affected_tests.py --ledger [--paths] each host test file against ITS commit in docs/round8/qa/LEDGER.md
  python tool/affected_tests.py --flows           each device flow (docs/round8/qa/flow_deps.json) against the ledger
  python tool/affected_tests.py --self-test

"Changed since C" = git diff C (committed + uncommitted) + untracked files; a .dart change made only of whole-line
comments / blank lines does not count. A host test depends on its transitive imports (package:pdf_nova/ = lib/,
relative imports, exports, parts; helpers such as screen_harness.dart included) and on the fixtures its test-side
sources name. pubspec, analysis_options, l10n, assets, the path dependency (third_party/) and build_runner outputs
select everything. A device flow depends on its lib/ paths in flow_deps.json, the "global" paths there, and its own
code in integration_test/round8_device_test.dart: its block in main(), or a top-level helper it uses (directly or
through another helper). Added imports alone change nothing; any other change outside a flow selects every flow.
"""
import json
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEDGER = 'docs/round8/qa/LEDGER.md'
FLOW_DEPS = 'docs/round8/qa/flow_deps.json'
DEVICE_TEST = 'integration_test/round8_device_test.dart'
GLOBAL = ('pubspec.yaml', 'pubspec.lock', 'analysis_options.yaml', 'l10n.yaml', 'build.yaml', 'lib/l10n/', 'tool/l10n/', 'assets/', 'third_party/')
GENERATED = ('.g.dart', '.freezed.dart', '.mocks.dart')
COMMIT = re.compile(r'^[0-9a-f]{7,40}$')


def git(*args):
    return subprocess.run(['git', *args], cwd=ROOT, capture_output=True, text=True, encoding='utf-8', check=True).stdout


def is_global(path):
    return path.startswith(GLOBAL) or path.endswith(GENERATED)


def meaningful(line):
    """A changed diff line that is not blank and not a whole-line // comment."""
    body = line[1:].strip()
    return bool(body) and not body.startswith('//')


def comment_only(diff_text):
    return not any(meaningful(l) for l in diff_text.splitlines() if l.startswith(('+', '-')) and not l.startswith(('+++', '---')))


_changed = {}


def changed_since(commit):
    """Repo-relative paths whose content really changed between <commit> and the working tree."""
    if commit not in _changed:
        paths = set(git('diff', '--name-only', commit).split()) | set(git('ls-files', '--others', '--exclude-standard').split())
        real = set()
        for p in paths:
            if p.endswith('.dart') and os.path.exists(os.path.join(ROOT, p)) and git('ls-tree', commit, '--', p).strip():
                if comment_only(git('diff', '-U0', commit, '--', p)):
                    continue
            real.add(p)
        _changed[commit] = real
    return _changed[commit]


_src = {}


def source(path):
    if path not in _src:
        try:
            with open(os.path.join(ROOT, path), encoding='utf-8', errors='replace') as f:
                _src[path] = f.read().replace('\r\n', '\n')
        except OSError:
            _src[path] = ''
    return _src[path]


DIRECTIVE = re.compile(r'^\s*(?:import|export|part)\b(.*?);', re.M | re.S)
URI = re.compile(r"""'([^']+)'|"([^"]+)\"""")


def deps_of(path, exists=lambda p: os.path.exists(os.path.join(ROOT, p))):
    out = []
    for m in DIRECTIVE.finditer(source(path)):
        for a, b in URI.findall(m.group(1)):
            uri = a or b
            if uri.startswith('package:pdf_nova/'):
                out.append('lib/' + uri[len('package:pdf_nova/'):])
            elif not uri.startswith(('dart:', 'package:')):
                out.append(os.path.normpath(os.path.join(os.path.dirname(path), uri)).replace('\\', '/'))
    return [p for p in out if exists(p)]


_closure = {}


def closure(path):
    if path not in _closure:
        seen, todo = {path}, [path]
        while todo:
            for d in deps_of(todo.pop()):
                if d not in seen:
                    seen.add(d)
                    todo.append(d)
        _closure[path] = seen
    return _closure[path]


def why_selected(test, commit):
    """None when <test> is unaffected since <commit>, else the reason it must run."""
    changed = changed_since(commit)
    if test in changed:
        return 'the test file changed'
    glob = sorted(p for p in changed if is_global(p))
    if glob:
        return f'{glob[0]} changed (selects every test)'
    deps = closure(test)
    hit = sorted(changed & deps)
    if hit:
        return f'{hit[0]} changed' + (f' (+{len(hit) - 1} more)' if len(hit) > 1 else '')
    # Fixtures and other non-Dart inputs named by the test-side sources (by file name or by their folder).
    side = ''.join(source(p) for p in deps if not p.startswith('lib/'))
    for p in sorted(changed):
        if p.endswith('.dart') or not p.startswith(('test/', 'test_assets/', 'integration_test/')):
            continue
        folder = os.path.dirname(p)
        if os.path.basename(p) in side or folder in side or folder.split('/', 1)[-1] in side:
            return f'{p} changed'
    return None


def host_tests():
    files = set(git('ls-files', 'test').split()) | set(git('ls-files', '--others', '--exclude-standard', 'test').split())
    return sorted(p for p in files if p.endswith('_test.dart') and os.path.exists(os.path.join(ROOT, p)))


def parse_ledger(text):
    """{first cell: the other cells} of every markdown table row."""
    rows = {}
    for line in text.splitlines():
        if not line.lstrip().startswith('|'):
            continue
        cells = [c.strip().strip('`').strip() for c in line.strip().strip('|').split('|')]
        if len(cells) >= 2 and not set(cells[0]) <= set('-: '):
            rows[cells[0]] = cells[1:]
    return rows


def first_word(cell):
    return cell.split()[0] if cell.split() else ''


def ledger_mode(paths_only):
    ledger = parse_ledger(source(LEDGER))
    run, ok, env = [], [], []
    for t in host_tests():
        cell = (ledger.get(t) or ['never confirmed'])[0]
        commit = first_word(cell)
        if cell.startswith('env-gated'):
            env.append((t, cell))
        elif not COMMIT.match(commit):
            run.append((t, 'never confirmed'))
        else:
            reason = why_selected(t, commit)
            (run if reason else ok).append((t, f'{reason} since {commit}' if reason else f'confirmed at {commit}'))
    if paths_only:
        print('\n'.join(t for t, _ in run))
        return
    for kind, rows in (('run', run), ('env', env), ('ok ', ok)):
        for t, r in rows:
            print(f'{kind}  {t}  {r}')
    print(f'# {len(run)} to run, {len(ok)} confirmed and unaffected, {len(env)} env-gated', file=sys.stderr)


# ---- device flows -------------------------------------------------------------------------------------------------

TYPE = re.compile(r'^(?:(?:abstract|sealed|final|base|interface|mixin)\s+)*(?:class|mixin|enum|extension type|extension|typedef)\s+([A-Za-z_]\w*)')
DECL = re.compile(r'^(?:[A-Za-z_][\w<>?,(){} ]*?\s+)?([A-Za-z_]\w*)\s*(?:\(|=|<|\{|;)')


def statements(lines):
    """main()'s top-level statements (indent 2) as 1-based (start, end) line ranges, and main's own range."""
    m0 = next((i for i, l in enumerate(lines) if l.startswith('void main(')), None)
    if m0 is None:
        return [], (0, 0)
    end = next((i for i in range(len(lines) - 1, m0, -1) if lines[i].startswith('}')), len(lines) - 1)
    starts = [i for i in range(m0 + 1, end) if re.match(r'^  \S', lines[i]) and not re.match(r'^  [})\]]', lines[i])]
    return [(s + 1, starts[k + 1] if k + 1 < len(starts) else end) for k, s in enumerate(starts)], (m0 + 1, end + 1)


def declarations(lines, main_start):
    """Top-level declarations before main(): {name: (start, end)} (1-based)."""
    heads = []
    for i in range(main_start - 1):
        m = TYPE.match(lines[i]) or DECL.match(lines[i])
        if lines[i][:1].isalpha() and m and not lines[i].startswith(('import ', 'export ', 'part ', 'library ')):
            heads.append((i, m.group(1)))
    return {n: (s + 1, heads[k + 1][0] if k + 1 < len(heads) else main_start - 1) for k, (s, n) in enumerate(heads)}


def changed_lines(diff_text):
    """(new-file line numbers, diff line) of each meaningful + / - line of a -U0 diff; a removed line is placed at the
    new-file lines around the removal."""
    out = []
    for m in re.finditer(r'^@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@.*\n((?:[-+ \\].*(?:\n|$))*)', diff_text, re.M):
        start, count = int(m.group(1)), int(m.group(2) or 1)
        n = start
        for l in m.group(3).splitlines():
            if l.startswith('+'):
                if meaningful(l):
                    out.append(((n,), l))
                n += 1
            elif l.startswith('-') and meaningful(l):
                out.append(((start, start + 1) if count == 0 else (start,), l))
    return out


def flows_touched(src, diff_text, keys):
    """Names (of {name: key}) whose code changed in a -U0 diff of the device test now holding [src]; '*' = all."""
    lines = src.split('\n')
    stmts, (m0, m1) = statements(lines)
    decls = declarations(lines, m0)
    def code(s, e):  # lines s..e without whole-line comments (a doc comment may name a helper it does not use)
        return '\n'.join(l for l in lines[s - 1:e] if not l.strip().startswith('//'))

    text = {n: code(s, e) for s, e in stmts for n, k in keys.items() if k in code(s, e)}
    hit, names = set(), set()
    for where, l in changed_lines(diff_text):
        for ln in where:
            if m0 <= ln <= m1:
                stmt = next(((s, e) for s, e in stmts if s <= ln <= e), None)
                mine = {n for n, k in keys.items() if stmt and k in '\n'.join(lines[stmt[0] - 1:stmt[1]])}
                if not mine:
                    return {'*'}  # setUpAll or another shared statement of main()
                hit |= mine
            elif l[1:].lstrip().startswith(('import ', 'export ')):
                if l.startswith('-'):
                    return {'*'}  # an added import changes no existing code; a removed / edited one may
            else:
                owner = next((n for n, (s, e) in decls.items() if s <= ln <= e), None)
                if owner is None:
                    return {'*'}
                names.add(owner)
    # Helpers using changed helpers, transitively, then the flows that use any of them.
    grew = True
    while names and grew:
        grew = False
        for n, (s, e) in decls.items():
            if n not in names and any(re.search(rf'\b{re.escape(x)}\b', code(s, e)) for x in names):
                names.add(n)
                grew = True
    return hit | {n for n, t in text.items() if any(re.search(rf'\b{re.escape(x)}\b', t) for x in names)}


def flows_mode():
    deps = json.loads(source(FLOW_DEPS))
    ledger = parse_ledger(source(LEDGER))
    flows = deps['flows']
    keys = {n: f['key'] for n, f in flows.items() if f.get('file', DEVICE_TEST) == DEVICE_TEST}
    touched = {}
    for name, f in flows.items():
        cells = (ledger.get(name, []) + ['never', 'never'])[:2]
        out = []
        for theme, cell in zip(('light', 'dark'), cells):
            commit = first_word(cell)
            if not COMMIT.match(commit):
                out.append(f'{theme}: RUN (never confirmed)')
                continue
            changed = changed_since(commit)
            target = f.get('file', DEVICE_TEST)
            reason = None
            if target in changed:
                if target != DEVICE_TEST or not git('ls-tree', commit, '--', target).strip():
                    reason = f'{target} changed'
                else:
                    if commit not in touched:
                        touched[commit] = flows_touched(source(target), git('diff', '-U0', commit, '--', target), keys)
                    if '*' in touched[commit] or name in touched[commit]:
                        reason = 'its code in the device test changed'
            if not reason:
                reason = next((f'{p} changed' for p in sorted(changed) if p.startswith(tuple(deps['global'])) or p.startswith(tuple(f['deps']))), None)
            out.append(f'{theme}: RUN ({reason} since {commit})' if reason else f'{theme}: confirmed at {commit}')
        print(f'{name}\n    ' + '; '.join(out))


# ---- self-test ----------------------------------------------------------------------------------------------------

def self_test():
    assert comment_only('--- a/x\n+++ b/x\n@@ -1 +1 @@\n-  // old note\n+  // new note\n+\n')
    assert not comment_only('@@ -1 +1 @@\n-  final a = 1; // note\n+  final a = 2; // note\n')
    assert not comment_only("@@ -1 +1 @@\n+  print('//');\n")
    _src['test/x_test.dart'] = "import 'package:pdf_nova/a.dart';\nimport '../helper.dart' if (dart.library.io) 'io.dart';\nexport 'b.dart' show B;\nimport 'package:flutter/material.dart';\n"
    assert deps_of('test/x_test.dart', exists=lambda p: True) == ['lib/a.dart', 'helper.dart', 'test/io.dart', 'test/b.dart'], deps_of('test/x_test.dart', exists=lambda p: True)
    assert is_global('pubspec.lock') and is_global('lib/l10n/app_en.arb') and is_global('lib/core/database/database.g.dart') and is_global('assets/fonts/x.ttf')
    assert not is_global('lib/core/pdf/pdf_ops.dart')
    led = parse_ledger('| file | commit | evidence |\n|---|---|---|\n| test/a_test.dart | 9886e99 | suite |\n| `test/b_test.dart` | never confirmed | - |\n')
    assert first_word(led['test/a_test.dart'][0]) == '9886e99' and not COMMIT.match(first_word(led['test/b_test.dart'][0])), led

    # Device test: a flow's own block, a helper it uses (also through another helper), an added import.
    src = '\n'.join([
        "import 'a.dart';",                       # 1
        'void low() {}',                          # 2
        'void helper() {',                        # 3
        '  low();',                               # 4
        '}',                                      # 5
        'void other() {}',                        # 6
        'void main() {',                          # 7
        '  setUpAll(() {});',                     # 8
        "  testWidgets('one', (t) async {",       # 9
        '    helper();',                          # 10
        '  });',                                  # 11
        "  testWidgets('two', (t) async {",       # 12
        '    other();',                           # 13
        '  });',                                  # 14
        '}',                                      # 15
    ])
    stmts, main = statements(src.split('\n'))
    assert stmts == [(8, 8), (9, 11), (12, 14)] and main == (7, 15), (stmts, main)
    assert set(declarations(src.split('\n'), 7)) == {'low', 'helper', 'other'}
    keys = {'one': "'one'", 'two': "'two'"}
    assert flows_touched(src, '@@ -13 +13 @@\n-    other(1);\n+    other();\n', keys) == {'two'}
    assert flows_touched(src, '@@ -2 +2 @@\n-void low() { x(); }\n+void low() {}\n', keys) == {'one'}
    assert flows_touched(src, '@@ -0,0 +1 @@\n+import \'a.dart\';\n', keys) == set()
    assert flows_touched(src, '@@ -8 +8 @@\n-  setUpAll(() { x(); });\n+  setUpAll(() {});\n', keys) == {'*'}
    assert flows_touched(src, '@@ -10,0 +11 @@\n+    // a note\n', keys) == set()
    # A new helper whose doc comment sits in the range of the helper above it: only its user is selected.
    src3 = '\n'.join(['void old() {}', '/// newer() is new', 'void newer() {}', 'void main() {', "  testWidgets('a', (t) async {", '    old();', '  });',
                      "  testWidgets('b', (t) async {", '    newer();', '  });', '}'])
    assert flows_touched(src3, '@@ -1,0 +2,2 @@\n+/// newer() is new\n+void newer() {}\n', {'a': "'a'", 'b': "'b'"}) == {'b'}
    assert list(declarations(['class CountingAds implements AdProvider {', '}', 'abstract class Base {}', 'void main() {'], 4)) == ['CountingAds', 'Base']
    assert changed_lines('@@ -5,0 +6,2 @@\n+    // why\n+    b();\n@@ -9 +11 @@\n-  // x\n+  // y\n@@ -20,2 +21,0 @@\n-  c();\n') == [((7,), '+    b();'), ((21, 22), '-  c();')]
    heads = ['Future<({ProviderContainer container, DocumentRepository repo})> app(WidgetTester t) async {',
             'Future<Document> runAndSave(WidgetTester t, ProviderContainer c, Finder action, {int seconds = 120}) async {',
             'class Soft {', "const _dark = bool.fromEnvironment('QA_DARK');", 'Set<String> words(String s) => {};']
    assert [DECL.match(l).group(1) for l in heads] == ['app', 'runAndSave', 'Soft', '_dark', 'words'], [DECL.match(l).group(1) for l in heads]

    # The real repository: a test's closure reaches lib/ through package imports and the screen harness.
    c = closure('test/widget/redact_screen_test.dart')
    assert 'lib/features/redaction/redact_screen.dart' in c and 'test/widget/screen_harness.dart' in c, sorted(c)[:20]
    print('affected_tests self-test: OK')


def main(argv):
    sys.stdout.reconfigure(encoding='utf-8')  # flow names carry → and ’ (Windows consoles default to cp1252)
    if not argv or argv[0] in ('-h', '--help'):
        print(__doc__)
    elif argv[0] == '--self-test':
        self_test()
    elif argv[0] == '--ledger':
        ledger_mode('--paths' in argv)
    elif argv[0] == '--flows':
        flows_mode()
    else:
        for t in host_tests():
            reason = why_selected(t, argv[0])
            if reason:
                print(f'{t}  ({reason})' if '--why' in argv else t)
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
