#!/usr/bin/env python3
"""Cut a component reference from a cached screen render.

Usage: python3 -I tool/crop_component.py <screen_slug> <name> x y w h
Box is in 1x Figma points; the crop gets the same 8 pt pad the goldens use.
Writes design/components/<name>.png (1x, downsampled from the @2x render).
"""
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
PAD = 8

slug, name, *box = sys.argv[1:]
x, y, w, h = (float(v) for v in box)
src = Image.open(ROOT / "design/screens" / f"{slug}@2x.png").convert("RGB")
crop = src.crop(
    (round((x - PAD) * 2), round((y - PAD) * 2), round((x + w + PAD) * 2), round((y + h + PAD) * 2))
)
out = crop.resize((round(w + 2 * PAD), round(h + 2 * PAD)), Image.LANCZOS)
out.save(ROOT / "design/components" / f"{name}.png")
print(f"{name}: {out.size[0]}x{out.size[1]} from {slug}")
