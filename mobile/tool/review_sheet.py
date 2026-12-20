#!/usr/bin/env python3
"""Side-by-side review sheet: Figma crop | Flutter golden, one row each.

Usage: python3 -I tool/review_sheet.py
Writes design/review/components_<n>.png (2x scale for legibility).
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
FIG = ROOT / "design/components"
GOLD = ROOT / "test/golden/components/goldens"
OUT = ROOT / "design/review"
SCALE, GAP, LABEL, MAXH = 2, 24, 44, 3000
FONT = ROOT / "assets/fonts/dm_sans_variable.ttf"

names = sorted(p.stem for p in FIG.glob("*.png") if (GOLD / p.name).exists())
font = ImageFont.truetype(str(FONT), 26)
small = ImageFont.truetype(str(FONT), 20)

rows = []
for n in names:
    a = Image.open(FIG / f"{n}.png").convert("RGB")
    b = Image.open(GOLD / f"{n}.png").convert("RGB")
    a = a.resize((a.width * SCALE, a.height * SCALE), Image.LANCZOS)
    b = b.resize((b.width * SCALE, b.height * SCALE), Image.LANCZOS)
    rows.append((n, a, b))

colw = max(max(a.width, b.width) for _, a, b in rows)
width = colw * 2 + GAP * 3
pages, page, h = [], [], 60
for r in rows:
    rh = LABEL + max(r[1].height, r[2].height) + GAP
    if page and h + rh > MAXH:
        pages.append(page)
        page, h = [], 60
    page.append(r)
    h += rh
pages.append(page)

OUT.mkdir(exist_ok=True)
for old in OUT.glob("components_*.png"):
    old.unlink()
for i, page in enumerate(pages, 1):
    height = 60 + sum(LABEL + max(a.height, b.height) + GAP for _, a, b in page)
    sheet = Image.new("RGB", (width, height), "white")
    d = ImageDraw.Draw(sheet)
    d.text((GAP, 16), "Figma", fill="#C4532F", font=font)
    d.text((GAP * 2 + colw, 16), "Flutter", fill="#1C1C1C", font=font)
    y = 60
    for n, a, b in page:
        d.text((GAP, y + 10), n.replace("_", " "), fill="#6B6862", font=small)
        y += LABEL
        sheet.paste(a, (GAP, y))
        sheet.paste(b, (GAP * 2 + colw, y))
        y += max(a.height, b.height) + GAP
        d.line((GAP, y - GAP // 2, width - GAP, y - GAP // 2), fill="#E6E2DA", width=2)
    out = OUT / f"components_{i}.png"
    sheet.save(out, optimize=True)
    print(out.relative_to(ROOT), sheet.size)
