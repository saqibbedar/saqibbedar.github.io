"""SEO consistency checks: sitemap coverage, canonical URLs, and JSON-LD validity."""
import json
import pathlib
import re
import sys
import xml.etree.ElementTree as ET

ORIGIN = "https://saqibbedar.github.io"
NS = {"sm": "http://www.sitemaps.org/schemas/sitemap/0.9"}

errors = []

# 1. Sitemap parses and covers every public page
try:
    locs = {el.text.strip() for el in ET.parse("sitemap.xml").getroot().findall("sm:url/sm:loc", NS)}
except ET.ParseError as exc:
    print(f"::error::sitemap.xml is not valid XML: {exc}")
    sys.exit(1)

pages = {
    pathlib.Path("index.html"): f"{ORIGIN}/",
    pathlib.Path("resume/resume.html"): f"{ORIGIN}/resume/resume.html",
    **{p: f"{ORIGIN}/{p.as_posix()}" for p in sorted(pathlib.Path("projects").glob("*.html"))},
}

for page, url in pages.items():
    if url not in locs:
        errors.append(f"{page} is not in sitemap.xml (expected <loc>{url}</loc>)")

for loc in sorted(locs - set(pages.values())):
    errors.append(f"sitemap.xml lists {loc}, but no such page exists")

# 2. Canonical URL matches the sitemap URL; JSON-LD blocks parse
canonical_re = re.compile(r'<link\s+rel="canonical"\s+href="([^"]+)"', re.S)
ld_re = re.compile(r'<script type="application/ld\+json">(.*?)</script>', re.S)

for page, url in pages.items():
    html = page.read_text(encoding="utf-8")
    m = canonical_re.search(html)
    if not m:
        errors.append(f"{page}: missing <link rel=\"canonical\">")
    elif m.group(1) != url:
        errors.append(f"{page}: canonical {m.group(1)} != {url}")
    for i, block in enumerate(ld_re.findall(html)):
        try:
            json.loads(block)
        except json.JSONDecodeError as exc:
            errors.append(f"{page}: JSON-LD block {i} is invalid: {exc}")

if errors:
    print("::error::SEO validation failed:")
    for e in errors:
        print(f"  - {e}")
    sys.exit(1)

print(f"✓ SEO: {len(pages)} pages in sitemap, canonicals match, JSON-LD parses.")
