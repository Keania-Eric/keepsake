"""Find what changed in Figma since design/raw/file.json was cached, and
map each change to our tokens and screens.

Usage (from mobile/):
  python3 -I tool/figma_diff.py --check      # 1 light API call: is Figma newer?
  python3 -I tool/figma_diff.py --fetch      # download to raw/file.new.json, then diff
  python3 -I tool/figma_diff.py OLD NEW      # diff two cached JSONs, offline
  python3 -I tool/figma_diff.py --accept     # after review: file.new.json → file.json
Options: --out PATH (report, default design/review/figma_diff.md),
         --limit N (changes listed per screen, default 30).

The report lists token-level changes first (a colour or text style used by a
token), then per-screen and per-component changes, then added/removed
screens. Token: $FIGMA_TOKEN or ~/.config/figma/token, never printed.
"""

import importlib.util
import json
import re
import shutil
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "design" / "raw"
CACHED = RAW / "file.json"
NEW = RAW / "file.new.json"
PREV = RAW / "file.prev.json"
INDEX_MD = ROOT / "design" / "INDEX.md"
THEME = ROOT / "lib" / "core" / "theme"
DEFAULT_OUT = ROOT / "design" / "review" / "figma_diff.md"

TEXT_KEYS = ("fontFamily", "fontWeight", "fontSize", "lineHeightPx",
             "letterSpacing", "italic", "textCase", "textDecoration",
             "textAlignHorizontal")
LAYOUT_KEYS = ("layoutMode", "itemSpacing", "paddingLeft", "paddingRight",
               "paddingTop", "paddingBottom", "primaryAxisAlignItems",
               "counterAxisAlignItems")


# ── Figma API (reuses figma_fetch's token handling) ─────────────────────────

def _fetch_module():
    spec = importlib.util.spec_from_file_location(
        "figma_fetch", Path(__file__).with_name("figma_fetch.py"))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def remote_version() -> dict:
    ff = _fetch_module()
    return ff.api(f"/files/{ff.FILE_KEY}?depth=1")


def fetch_new() -> None:
    ff = _fetch_module()
    print("GET file JSON …")
    data = ff.api(f"/files/{ff.FILE_KEY}")
    NEW.write_text(json.dumps(data))
    print(f"  saved {NEW.relative_to(ROOT)} ({NEW.stat().st_size // 1024} KB)")


# ── Normalising nodes ───────────────────────────────────────────────────────

def hexc(c: dict, opacity: float = 1.0) -> str:
    a = c.get("a", 1) * opacity
    s = "#%02X%02X%02X" % (round(c["r"] * 255), round(c["g"] * 255),
                           round(c["b"] * 255))
    return s if a >= 0.995 else f"{s}@{a:.2f}"


def paints(ps) -> list:
    out = []
    for p in ps or []:
        if p.get("visible", True) is False:
            continue
        t = p["type"]
        if t == "SOLID":
            out.append(hexc(p["color"], p.get("opacity", 1)))
        elif t.startswith("GRADIENT"):
            stops = ",".join(f"{hexc(s['color'])}@{s['position']:.2f}"
                             for s in p.get("gradientStops", []))
            out.append(f"{t[9:].lower()}({stops})")
        elif t == "IMAGE":
            out.append(f"image:{p.get('imageRef', '')[:8]}")
        else:
            out.append(t.lower())
    return out


def effects(es) -> list:
    out = []
    for e in es or []:
        if e.get("visible", True) is False:
            continue
        o = e.get("offset", {})
        col = hexc(e["color"]) if "color" in e else ""
        out.append(f"{e['type'].lower()}({o.get('x', 0):g},{o.get('y', 0):g},"
                   f"{e.get('radius', 0):g},{e.get('spread', 0):g},{col})")
    return out


def r1(v):
    return None if v is None else round(v * 2) / 2


def props(n: dict, parent: dict | None) -> dict:
    """The design-relevant properties of a node, rounded to drown noise."""
    b = n.get("absoluteBoundingBox") or {}
    pb = (parent or {}).get("absoluteBoundingBox") or {}
    p = {
        "name": n.get("name"),
        "type": n.get("type"),
        "visible": n.get("visible", True),
        "opacity": round(n.get("opacity", 1), 2),
        "size": (r1(b.get("width")), r1(b.get("height"))),
        "fills": paints(n.get("fills")),
        "strokes": paints(n.get("strokes")),
        "strokeWeight": n.get("strokeWeight") if n.get("strokes") else None,
        "radius": n.get("rectangleCornerRadii") or n.get("cornerRadius"),
        "effects": effects(n.get("effects")),
    }
    if b and pb:
        p["pos"] = (r1(b["x"] - pb["x"]), r1(b["y"] - pb["y"]))
    if n.get("type") == "TEXT":
        p["text"] = n.get("characters")
        st = n.get("style", {})
        for k in TEXT_KEYS:
            v = st.get(k)
            p[k] = round(v, 1) if isinstance(v, float) else v
    for k in LAYOUT_KEYS:
        if k in n:
            p[k] = n[k]
    return p


def index(doc: dict) -> dict:
    """id → (props, parent id, node type, name)."""
    out = {}

    def walk(n, parent):
        out[n["id"]] = (props(n, parent), parent["id"] if parent else None,
                        n.get("type"), n.get("name", ""))
        for c in n.get("children", []):
            walk(c, n)

    walk(doc["document"], None)
    return out


# ── Where a node lives: screen (INDEX.md) or component ─────────────────────

def screens_from_index() -> dict:
    out = {}
    for line in INDEX_MD.read_text().splitlines():
        m = re.match(r"\|\s*([^|]+?)\s*\|\s*`(\d+:\d+)`", line)
        if m:
            out[m.group(2)] = m.group(1)
    return out


def owner(nid: str, idx: dict, screens: dict) -> tuple[str, str, str] | None:
    """("screen", label, id) or ("component", name, id); None for archived
    screens and the handoff/guide boards."""
    cur = nid
    while cur:
        if cur in screens:
            return "screen", screens[cur], cur
        entry = idx.get(cur)
        if entry is None:
            return None
        _, parent, typ, name = entry
        if typ in ("COMPONENT", "COMPONENT_SET"):
            if name.startswith(("Screen / ", "Screen (old)")):
                return None
            parent_typ = idx.get(parent, (None, None, None, ""))[2]
            if typ == "COMPONENT" and parent_typ == "COMPONENT_SET":
                cur = parent
                continue
            return "component", name, cur
        cur = parent
    return None


# ── Our tokens ──────────────────────────────────────────────────────────────

def argb_to_figma(argb: str) -> str:
    a, rgb = int(argb[:2], 16) / 255, argb[2:].upper()
    return f"#{rgb}" if a >= 0.995 else f"#{rgb}@{a:.2f}"


def colour_tokens() -> dict:
    """'#C2552F' → ['AppColors.accent', 'AppCover.sealInk', …]."""
    out = defaultdict(list)
    for f in sorted(THEME.glob("*.dart")):
        cls = None
        for line in f.read_text().splitlines():
            m = re.match(r"\s*(?:abstract\s+)?(?:final\s+)?class\s+(\w+)", line)
            if m:
                cls = m.group(1)
            for name, argb in re.findall(
                    r"\b(\w+)\s*[:=]\s*(?:const\s+)?Color\(0x([0-9A-Fa-f]{8})\)", line):
                if name != "static":
                    out[argb_to_figma(argb)].append(f"{cls}.{name}")
    return {k: sorted(set(v)) for k, v in out.items()}


FAMILY = {"dmSans": "DM Sans", "instrument": "Instrument Serif"}


def text_tokens() -> list:
    """[(family, size, line height, 'AppTypography.name')]."""
    out = []
    src = (THEME / "app_typography.dart").read_text()
    for name, fn, size, lh in re.findall(
            r"^\s+(\w+): (dmSans|instrument)\(\s*([\d.]+),\s*([\d.]+)", src, re.M):
        out.append((FAMILY[fn], float(size), float(lh), f"AppTypography.{name}"))
    return out


def text_token_for(p: dict, toks: list) -> list:
    fam, size, lh = p.get("fontFamily"), p.get("fontSize"), p.get("lineHeightPx")
    if not fam or size is None:
        return []
    return [t[3] for t in toks
            if fam.startswith(t[0]) and abs(t[1] - size) < 0.05
            and (lh is None or abs(t[2] - lh) <= 0.15)]


# ── Diff ────────────────────────────────────────────────────────────────────

def fmt(v) -> str:
    if isinstance(v, (list, tuple)):
        return "[" + ", ".join(fmt(x) for x in v) + "]" if v else "none"
    if isinstance(v, str) and len(v) > 60:
        return repr(v[:57] + "…")
    return repr(v) if isinstance(v, str) else str(v)


def diff(old: dict, new: dict, limit: int = 30) -> str:
    screens = screens_from_index()
    a, b = index(old), index(new)
    colours, texts = colour_tokens(), text_tokens()

    by_owner = defaultdict(list)            # (kind, label) → lines
    token_hits = defaultdict(lambda: defaultdict(set))  # token → change → owners
    other = 0

    def where(nid, idx):
        return owner(nid, idx, screens)

    def path(nid, idx, stop=None):
        names, cur = [], nid
        while cur and cur != stop and cur not in screens and len(names) < 4:
            e = idx.get(cur)
            if not e:
                break
            names.append(e[3])
            cur = e[1]
        return " › ".join(reversed(names))

    for nid in sorted(set(a) & set(b)):
        pa, pb = a[nid][0], b[nid][0]
        if pa == pb:
            continue
        w = where(nid, b)
        label = w[1] if w else None
        changes = []
        for k in pa.keys() | pb.keys():
            va, vb = pa.get(k), pb.get(k)
            if va == vb:
                continue
            changes.append(f"{k}: {fmt(va)} → {fmt(vb)}")
            if k in ("fills", "strokes"):
                for ca, cb in zip(va or [], vb or []):
                    if ca != cb:
                        for t in colours.get(ca, []):
                            token_hits[t][f"{ca} → {cb}"].add(label or "other")
            if k in ("fontSize", "lineHeightPx", "fontFamily", "fontWeight",
                     "letterSpacing"):
                for t in text_token_for(pa, texts):
                    token_hits[t][f"{k} {fmt(va)} → {fmt(vb)}"].add(label or "other")
        if not w:
            other += 1
            continue
        by_owner[w[:2]].append(
            f"`{nid}` {path(nid, b, w[2])} — " + "; ".join(sorted(changes)))

    added = set(b) - set(a)
    removed = set(a) - set(b)
    # Only the top of an added or removed subtree.
    for ids, idx, sign, verb in ((added, b, "+", "added"), (removed, a, "−", "removed")):
        for nid in sorted(ids):
            if idx[nid][1] in ids:
                continue
            w = where(nid, idx)
            if w:
                by_owner[w[:2]].append(
                    f"`{nid}` {sign} {verb} {idx[nid][2].lower()} {path(nid, idx, w[2])}")

    # Report.
    out = ["# Figma diff", "",
           f"- Cached: version {old.get('version')} · {old.get('lastModified')}",
           f"- New: version {new.get('version')} · {new.get('lastModified')}", ""]
    if not by_owner and not token_hits and not other:
        out.append("No design changes found.")
        return "\n".join(out) + "\n"

    out += ["## Tokens to update", ""]
    if token_hits:
        for tok in sorted(token_hits):
            for change, owners in sorted(token_hits[tok].items()):
                shown = ", ".join(sorted(owners)[:6])
                more = f" +{len(owners) - 6}" if len(owners) > 6 else ""
                out.append(f"- **{tok}** {change} — {shown}{more}")
    else:
        out.append("None: no changed value matches a token.")
    out.append("")

    for kind, title in (("screen", "Screens"), ("component", "Components")):
        groups = {k: v for k, v in by_owner.items() if k[0] == kind}
        out += [f"## {title} ({len(groups)})", ""]
        for (_, label), lines in sorted(groups.items()):
            out.append(f"### {label} — {len(lines)} change(s)")
            out += [f"- {l}" for l in lines[:limit]]
            if len(lines) > limit:
                out.append(f"- … {len(lines) - limit} more")
            out.append("")

    new_screens = [screens[i] for i in screens if i in b and i not in a]
    gone = [screens[i] for i in screens if i in a and i not in b]
    unknown = [b[i][3] for i in added
               if b[i][2] == "COMPONENT" and b[i][3].startswith("Screen / ")]
    out += ["## Screens added or removed", ""]
    out += [f"- + {s}" for s in new_screens + unknown] or []
    out += [f"- − {s}" for s in gone] or []
    if not (new_screens or unknown or gone):
        out.append("None.")
    out += ["", f"_{other} change(s) on handoff/guide boards not tied to a "
                 "screen or component are left out._", "",
            "## Next", "",
            "1. Update the tokens above in `lib/core/theme/`, and the widgets for",
            "   component changes.",
            "2. Re-render the changed screens: delete their PNGs in",
            "   `design/screens/` and run `python3 -I tool/figma_fetch.py --step screens`.",
            "3. `flutter test --update-goldens test/golden`, then",
            "   `tool/visual_diff.py` on each changed screen.",
            "4. `python3 -I tool/figma_diff.py --accept` to make the new JSON the cache."]
    return "\n".join(out) + "\n"


# ── CLI ─────────────────────────────────────────────────────────────────────

def main(argv: list) -> None:
    out = Path(argv[argv.index("--out") + 1]) if "--out" in argv else DEFAULT_OUT
    limit = int(argv[argv.index("--limit") + 1]) if "--limit" in argv else 30
    files = [a for a in argv if a.endswith(".json")]
    cached = json.loads(CACHED.read_text()) if not files else None

    if "--accept" in argv:
        if not NEW.exists():
            sys.exit("Nothing to accept: run --fetch first.")
        shutil.copy2(CACHED, PREV)
        NEW.replace(CACHED)
        print(f"Cache updated; previous kept as {PREV.relative_to(ROOT)}.")
        return
    if "--check" in argv:
        r = remote_version()
        same = r.get("version") == cached.get("version")
        print(f"Cached {cached.get('version')} ({cached.get('lastModified')}); "
              f"Figma {r.get('version')} ({r.get('lastModified')}).")
        print("Up to date." if same else "Figma has changed: run --fetch.")
        return
    if "--fetch" in argv:
        r = remote_version()
        if r.get("version") == cached.get("version"):
            print("Up to date: nothing to fetch.")
            return
        fetch_new()
        old, new = cached, json.loads(NEW.read_text())
    elif len(files) == 2:
        old, new = (json.loads(Path(f).read_text()) for f in files)
    elif NEW.exists():
        old, new = cached, json.loads(NEW.read_text())
    else:
        sys.exit(__doc__)

    report = diff(old, new, limit)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(report)
    print(report if len(report) < 4000 else report[:4000] + "\n…")
    print(f"Report: {out.relative_to(ROOT) if out.is_relative_to(ROOT) else out}")


if __name__ == "__main__":
    main(sys.argv[1:])
