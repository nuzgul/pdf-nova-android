"""Checks docs/play/STORE_LISTING.md against Google Play's length limits."""
import re
import sys
from pathlib import Path

LIMITS = {"title": 30, "short": 80, "full": 4000, "notes": 500}
text = Path(__file__).resolve().parents[2].joinpath("docs/play/STORE_LISTING.md").read_text(encoding="utf-8")

failed = False
for field, lang, body in re.findall(r"<!-- (\w+):(\w+) -->\n(.*?)\n<!-- /\1:\2 -->", text, re.S):
    n, limit = len(body), LIMITS[field]
    failed |= n > limit
    print(f"{'OK  ' if n <= limit else 'OVER'} {field}:{lang} {n}/{limit}")
sys.exit(1 if failed else 0)
