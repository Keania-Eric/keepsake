#!/usr/bin/env python3
"""Compare a Figma reference PNG with a Flutter golden.

Usage: visual_diff.py FIGMA.png FLUTTER.png [-o OUT.png] [--threshold 24]
Prints mismatch % and bounding boxes of differing regions; writes a
side-by-side composite: Figma | Flutter | diff heat-map.
"""
import argparse
import os

from PIL import Image, ImageChops, ImageDraw


def regions(mask, cell=16):
    """Coarse grid of differing cells merged into row-wise boxes."""
    w, h = mask.size
    px = mask.load()
    hot = set()
    for cy in range(0, h, cell):
        for cx in range(0, w, cell):
            hits = sum(
                1
                for y in range(cy, min(cy + cell, h), 2)
                for x in range(cx, min(cx + cell, w), 2)
                if px[x, y]
            )
            if hits > 3:
                hot.add((cx, cy))
    # flood-merge adjacent cells
    boxes, seen = [], set()
    for c in sorted(hot):
        if c in seen:
            continue
        stack, xs, ys = [c], [], []
        while stack:
            cur = stack.pop()
            if cur in seen or cur not in hot:
                continue
            seen.add(cur)
            xs.append(cur[0]); ys.append(cur[1])
            for dx, dy in ((cell, 0), (-cell, 0), (0, cell), (0, -cell)):
                stack.append((cur[0] + dx, cur[1] + dy))
        boxes.append((min(xs), min(ys), max(xs) + cell, max(ys) + cell))
    return boxes


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("figma")
    ap.add_argument("flutter")
    ap.add_argument("-o", "--out", default="visual_diff.png")
    ap.add_argument("--threshold", type=int, default=24, help="per-channel noise tolerance")
    a = ap.parse_args()

    fig = Image.open(a.figma).convert("RGB")
    flu = Image.open(a.flutter).convert("RGB")
    if fig.size != flu.size:
        print(f"SIZE MISMATCH figma={fig.size} flutter={flu.size} (resizing flutter for comparison)")
        flu = flu.resize(fig.size, Image.LANCZOS)

    diff = ImageChops.difference(fig, flu).convert("L")
    mask = diff.point(lambda v: 255 if v > a.threshold else 0)
    w, h = fig.size
    changed = sum(1 for v in mask.getdata() if v)
    print(f"size={w}x{h} mismatch={100 * changed / (w * h):.2f}%")
    boxes = regions(mask)
    for b in boxes[:20]:
        print(f"  region x={b[0]}..{b[2]} y={b[1]}..{b[3]}")
    if len(boxes) > 20:
        print(f"  …{len(boxes) - 20} more regions")

    heat = Image.composite(Image.new("RGB", fig.size, (255, 0, 80)), fig.point(lambda v: v // 3 + 170), mask)
    d = ImageDraw.Draw(heat)
    for b in boxes:
        d.rectangle(b, outline=(0, 120, 255), width=2)
    gap = 12
    out = Image.new("RGB", (w * 3 + gap * 2, h), (255, 255, 255))
    for i, im in enumerate((fig, flu, heat)):
        out.paste(im, (i * (w + gap), 0))
    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    out.save(a.out)
    print(f"composite={a.out}")


if __name__ == "__main__":
    main()
