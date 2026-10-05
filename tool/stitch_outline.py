"""Readable outline of a Stitch screen's HTML: element tree with the layout-relevant Tailwind classes and text.
Usage: PYTHONUTF8=1 python tool/stitch_outline.py design_reference/v2/settings.html [max_depth]"""
import re
import sys
from html.parser import HTMLParser

KEEP = re.compile(r'^(-?(flex|grid|inline|hidden|block|absolute|fixed|sticky|relative|col-span|grid-cols|gap|space-|p[xytblr]?-|m[xytblr]?-|w-|h-|min-|max-|rounded|bg-|from-|to-|via-|border|ring|shadow|text-|font-|uppercase|tracking|leading|items-|justify-|self-|aspect|overflow|truncate|line-clamp|opacity|divide|order|basis|shrink|grow)|sm:|md:)')
SKIP = {'script', 'style', 'svg', 'head', 'path', 'noscript'}
VOID = {'img', 'input', 'br', 'hr', 'meta', 'link', 'source'}


class Outline(HTMLParser):
    def __init__(self, max_depth):
        super().__init__(convert_charrefs=True)
        self.stack, self.out, self.skip, self.max_depth = [], [], 0, max_depth

    def handle_starttag(self, tag, attrs):
        if tag in SKIP:
            self.skip += 1
            return
        if self.skip:
            return
        a = dict(attrs)
        cls = ' '.join(c for c in (a.get('class') or '').split() if KEEP.match(c) and 'hover:' not in c and 'transition' not in c)
        extra = []
        for k in ('type', 'placeholder', 'value', 'aria-label', 'title', 'alt', 'checked'):
            if k in a:
                extra.append(f'{k}="{(a[k] or "")[:40]}"')
        icon = 'material-symbols' in (a.get('class') or '')
        depth = len(self.stack)
        if depth <= self.max_depth:
            self.out.append(['  ' * depth + (f'<{tag}' + (f' .{cls}' if cls else '') + (' ' + ' '.join(extra) if extra else '') + '>'), icon])
        if tag not in VOID:
            self.stack.append(tag)

    def handle_endtag(self, tag):
        if tag in SKIP:
            self.skip = max(0, self.skip - 1)
            return
        if self.skip or tag in VOID:
            return
        while self.stack:
            if self.stack.pop() == tag:
                break

    def handle_data(self, data):
        if self.skip:
            return
        t = ' '.join(data.split())
        if not t or len(self.stack) > self.max_depth + 1:
            return
        if self.out and self.out[-1][1]:  # material icon name
            self.out[-1][0] += f' [icon:{t}]'
            self.out[-1][1] = False
        else:
            self.out.append(['  ' * len(self.stack) + f'"{t[:120]}"', False])


def main():
    path = sys.argv[1]
    depth = int(sys.argv[2]) if len(sys.argv) > 2 else 40
    html = open(path, encoding='utf-8', errors='ignore').read()
    body = html[html.find('<body'):] if '<body' in html else html
    p = Outline(depth)
    p.feed(body)
    print('\n'.join(line for line, _ in p.out))


if __name__ == '__main__':
    main()
