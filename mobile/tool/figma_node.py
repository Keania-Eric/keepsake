"""Print a compact spec of Figma nodes from the cached design/raw/file.json.

Usage (from mobile/): python3 -I tool/figma_node.py <node-id|"name:<component name>"> [depth] [--clip]
--clip hides nodes outside the root's bounds and flattens screen-sized wrappers.
"""

import json
import sys
from pathlib import Path

DATA = json.loads((Path(__file__).resolve().parent.parent / "design/raw/file.json").read_text())


def index(n, out):
    out[n["id"]] = n
    for c in n.get("children", []):
        index(c, out)
    return out


IDX = index(DATA["document"], {})


def hexc(c, o=1.0):
    a = c.get("a", 1) * o
    s = "#%02X%02X%02X" % (round(c["r"] * 255), round(c["g"] * 255), round(c["b"] * 255))
    return s if a >= 0.999 else s + "@%.2f" % a


def paints(ps):
    out = []
    for p in ps or []:
        if p.get("visible", True) is False:
            continue
        if p["type"] == "SOLID":
            out.append(hexc(p["color"], p.get("opacity", 1)))
        elif p["type"].startswith("GRADIENT"):
            stops = ",".join(f"{hexc(s['color'])}@{s['position']:.2f}" for s in p["gradientStops"])
            out.append(f"{p['type'][9:].lower()}({stops})")
        else:
            out.append(p["type"].lower())
    return out


CLIP = None  # (x0, y0, x1, y1) in absolute coords when --clip is given


def outside(bb):
    if CLIP is None or not bb:
        return False
    return bb["x"] >= CLIP[2] or bb["y"] >= CLIP[3] or bb["x"] + bb["width"] <= CLIP[0] or bb["y"] + bb["height"] <= CLIP[1]


def dump(n, depth, maxd, origin):
    if n.get("visible") is False:
        return
    bb = n.get("absoluteBoundingBox") or {}
    if outside(bb):
        return
    # Screen-sized wrappers from the Framer import: show their children only.
    if CLIP is not None and bb.get("width", 0) >= 380 and bb.get("height", 0) >= 800 and n["type"] != "COMPONENT":
        for c in n.get("children", []):
            dump(c, depth, maxd, origin)
        return
    x = bb.get("x", 0) - origin[0]
    y = bb.get("y", 0) - origin[1]
    parts = [f"{n['type'].lower()} {n['id']} '{n['name'][:40]}' {bb.get('width', 0):.1f}x{bb.get('height', 0):.1f} @{x:.1f},{y:.1f}"]
    f = paints(n.get("fills"))
    if f:
        parts.append("fill=" + "|".join(f))
    s = paints(n.get("strokes"))
    if s:
        parts.append(f"stroke={'|'.join(s)} w={n.get('strokeWeight')} {n.get('strokeAlign', '').lower()}"
                     + (f" dash={n['strokeDashes']}" if n.get("strokeDashes") else ""))
    if n.get("cornerRadius"):
        parts.append(f"r={n['cornerRadius']:g}")
    if n.get("rectangleCornerRadii"):
        parts.append("r=" + ",".join(f"{r:g}" for r in n["rectangleCornerRadii"]))
    if n.get("opacity", 1) < 1:
        parts.append(f"opacity={n['opacity']:.2f}")
    for e in n.get("effects", []):
        if e.get("visible", True):
            o = e.get("offset", {})
            parts.append(f"{e['type'].lower()}({hexc(e['color']) if 'color' in e else ''} {o.get('x', 0):g},{o.get('y', 0):g} b{e.get('radius', 0):g} s{e.get('spread', 0):g})")
    if n["type"] == "TEXT":
        st = n["style"]
        parts.append(f"\"{n['characters'][:60]}\" {st['fontFamily']} {st.get('fontWeight')} {st['fontSize']:g}/{st.get('lineHeightPx', 0):.1f} ls={st.get('letterSpacing', 0):.2f}"
                     + (" italic" if st.get("italic") else "") + f" align={st.get('textAlignHorizontal', '').lower()}")
    print("  " * depth + " ".join(parts))
    if depth < maxd:
        for c in n.get("children", []):
            dump(c, depth + 1, maxd, origin)


def main():
    global CLIP
    args = [a for a in sys.argv[1:] if a != "--clip"]
    key = args[0]
    maxd = int(args[1]) if len(args) > 1 else 6
    if key.startswith("name:"):
        name = key[5:]
        ids = [i for i, c in DATA["components"].items() if c["name"] == name]
        if not ids:
            sys.exit(f"no component named {name!r}")
        key = ids[0]
    node = IDX[key.replace("-", ":")]
    bb = node.get("absoluteBoundingBox") or {}
    if "--clip" in sys.argv:
        CLIP = (bb["x"], bb["y"], bb["x"] + bb["width"], bb["y"] + bb["height"])
    dump(node, 0, maxd, (bb.get("x", 0), bb.get("y", 0)))


if __name__ == "__main__":
    main()
