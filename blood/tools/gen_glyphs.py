#!/usr/bin/env python3
"""Writes assets/glyphs.tsv (character, name, category, keywords) from src/lib/glyph/src/glyph.cpp."""
import pathlib
import re

root = pathlib.Path(__file__).resolve().parents[2]
text = (root / "src/lib/glyph/src/glyph.cpp").read_text(encoding="utf-8")
STR = r'"((?:[^"\\]|\\.)*)"'

pool_at = text.index("kw_pool = {{")
items_at = text.index("g_items = {{")
sections_at = text.index("g_sections = {{")
unescape = lambda s: re.sub(r"\\(.)", r"\1", s)
pool = [unescape(m) for m in re.findall(STR, text[pool_at:items_at])]
labels = dict(re.findall(r"\{Category::(\w+), Kind::\w+,\s*" + STR, text[sections_at:]))

row = re.compile(
    r"\{" + STR + r",\s*" + STR
    + r",\s*(?:\{kw_pool\.data\(\) \+ (\d+), (\d+)\}|\{\}),\s*Kind::\w+,\s*Category::(\w+),\s*(?:true|false)\}"
)
rows = []
for char, name, at, count, category in row.findall(text[items_at:sections_at]):
    words = pool[int(at) : int(at) + int(count)] if at else []
    rows.append("\t".join([unescape(char), unescape(name), labels[category], " ".join(words)]))

expected = int(re.search(r"std::array<Item, (\d+)> g_items", text).group(1))
assert len(rows) == expected, f"parsed {len(rows)} of {expected} glyphs"
(root / "blood/assets/glyphs.tsv").write_text("\n".join(rows) + "\n", encoding="utf-8")
