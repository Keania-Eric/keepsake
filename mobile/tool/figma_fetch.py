"""Fetch the Keepsake Figma file once via the REST API and cache it in design/.

Token: $FIGMA_TOKEN, else ~/.config/figma/token. Never printed.
Usage (from mobile/): python3 -I tool/figma_fetch.py [--step file|screens|covers|all]
Makes at most 3 API calls (file JSON, screen renders, cover/spine renders).
Skips any step whose output already exists.
"""

import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

FILE_KEY = "2lfbAuSkCVRRffT5LwgGd1"
PAGE_ID = "0:1"
WELCOME_ID = "78:8502"
EXPORT_FRAME_ID = "78:13314"
API = "https://api.figma.com/v1"

ROOT = Path(__file__).resolve().parent.parent
DESIGN = ROOT / "design"
RAW = DESIGN / "raw"
SCREENS = DESIGN / "screens"
COVERS = ROOT / "assets" / "images" / "books"


def token() -> str:
    t = os.environ.get("FIGMA_TOKEN", "").strip()
    if not t:
        p = Path.home() / ".config" / "figma" / "token"
        if p.exists():
            t = p.read_text().strip()
    if not t:
        sys.exit("No token: set FIGMA_TOKEN or write ~/.config/figma/token")
    return t


def api(path: str) -> dict:
    req = urllib.request.Request(API + path, headers={"X-Figma-Token": token()})
    try:
        with urllib.request.urlopen(req, timeout=300) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        retry = e.headers.get("Retry-After")
        tier = e.headers.get("X-Figma-Plan-Tier")
        limit = e.headers.get("X-Figma-Rate-Limit-Type")
        sys.exit(f"HTTP {e.code} on {path.split('?')[0]} retry-after={retry} tier={tier} limit={limit}: {e.read()[:300]!r}")


def download(url: str, dest: Path) -> None:
    for attempt in range(3):
        try:
            with urllib.request.urlopen(url, timeout=120) as r:
                dest.write_bytes(r.read())
            return
        except urllib.error.URLError:
            time.sleep(2 * (attempt + 1))
    print(f"  failed to download {dest.name}")


def slug(name: str) -> str:
    name = name.replace("Screen / ", "").replace("’", "").replace("'", "")
    name = name.replace("·", " ").replace("&", "and")
    return re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_")


def load_file() -> dict:
    out = RAW / "file.json"
    if out.exists():
        return json.loads(out.read_text())
    print("GET file JSON …")
    data = api(f"/files/{FILE_KEY}")
    RAW.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(data))
    print(f"  saved {out.relative_to(ROOT)} ({out.stat().st_size // 1024} KB)")
    return data


def find(node: dict, node_id: str):
    if node.get("id") == node_id:
        return node
    for c in node.get("children", []):
        hit = find(c, node_id)
        if hit:
            return hit
    return None


def render(ids: dict, folder: Path, scale: int, suffix: str = "") -> None:
    todo = {i: n for i, n in ids.items() if not (folder / f"{n}{suffix}.png").exists()}
    if not todo:
        print(f"  {folder.relative_to(ROOT)}: all cached")
        return
    print(f"GET images ×{len(todo)} at {scale}x …")
    res = api(f"/images/{FILE_KEY}?ids={','.join(todo)}&format=png&scale={scale}")
    folder.mkdir(parents=True, exist_ok=True)
    for node_id, url in (res.get("images") or {}).items():
        if url:
            download(url, folder / f"{todo[node_id]}{suffix}.png")
        else:
            print(f"  no render for {node_id}")
    print(f"  saved {len(todo)} PNGs to {folder.relative_to(ROOT)}")


def main() -> None:
    step = sys.argv[sys.argv.index("--step") + 1] if "--step" in sys.argv else "all"
    data = load_file()
    if step == "file":
        return
    page = find(data["document"], PAGE_ID)
    if page is None:
        sys.exit("page 0:1 not found")
    if step in ("screens", "all"):
        screens = {
            c["id"]: slug(c["name"])
            for c in page["children"]
            if c["name"].startswith("Screen / ") or c["id"] == WELCOME_ID
        }
        render(screens, SCREENS, scale=2, suffix="@2x")
    if step in ("covers", "all"):
        export = find(page, EXPORT_FRAME_ID) or {}
        books = {}

        def walk(n):
            if n["name"].startswith(("Cover · ", "Spine · ")):
                books[n["id"]] = slug(n["name"])
                return
            for c in n.get("children", []):
                walk(c)

        walk(export)
        render(books, COVERS, scale=3, suffix="@3x")
    if step in ("icons", "all"):
        render_svg(ICONS, ROOT / "assets" / "icons")
    if step in ("fills", "all"):
        image_fills(page)


def image_fills(page: dict) -> None:
    """Originals of every image fill used by live screens (textures, demo photos)."""
    folder = RAW / "image_fills"
    used = set()

    def walk(n):
        for f in n.get("fills", []):
            if f.get("type") == "IMAGE" and f.get("visible", True):
                used.add(f["imageRef"])
        for c in n.get("children", []):
            walk(c)

    for c in page["children"]:
        if c["name"].startswith("Screen / ") or c["id"] in (WELCOME_ID, "78:203"):
            walk(c)
    if folder.exists() and len(list(folder.iterdir())) >= len(used):
        print(f"  {folder.relative_to(ROOT)}: all cached")
        return
    print(f"GET image fills ({len(used)} used) …")
    urls = api(f"/files/{FILE_KEY}/images").get("meta", {}).get("images", {})
    folder.mkdir(parents=True, exist_ok=True)
    for ref in sorted(used):
        if urls.get(ref):
            download(urls[ref], folder / ref)
    print(f"  saved {len(used)} originals to {folder.relative_to(ROOT)}")


# Design Guide › Foundations › Icons: the "Icon" frame inside each tile.
ICONS = {
    # 06a More menu glyphs (text nodes, exported as outlines).
    "78:9862": "menu_rename",
    "78:9867": "menu_preview",
    "78:9875": "menu_duplicate",
    "78:9883": "menu_share",
    "78:9891": "menu_delete",
    "78:11040": "tool_rotate",
    "78:11046": "tool_fit",
    "78:11052": "tool_flip",
    "78:11059": "tool_reset",
    "78:41113": "gift",
    "78:41122": "check_filled",
    "78:41129": "progress_ring",
    "78:41136": "circle_empty",
    "78:41142": "key_delete",
    "78:41149": "back_chevron",
    "78:41155": "circle_outline",
    "78:41162": "check_filled_small",
    "78:41169": "alert",
    "78:41177": "close",
    "78:41183": "preview_light",
    "78:41189": "radio_on",
    "78:41196": "radio_off",
    "78:41098": "status_bar",
    # Nav bar · back + title + more (06): the ⋯ action.
    "78:41262": "more",
    # Design Guide › 03/04 component icons.
    "78:42639": "plus",
    "78:42741": "bin",
    "78:42917": "phone",
    "78:42926": "google",
    "78:42922": "apple",
    # 78:42785 flag_ng: SVG wraps a PNG; extracted to assets/images/flag_ng.png.
}


def render_svg(ids: dict, folder: Path) -> None:
    todo = {i: n for i, n in ids.items() if not (folder / f"{n}.svg").exists()}
    if not todo:
        print(f"  {folder.relative_to(ROOT)}: all cached")
        return
    print(f"GET images ×{len(todo)} as SVG …")
    res = api(f"/images/{FILE_KEY}?ids={','.join(todo)}&format=svg&svg_outline_text=true")
    folder.mkdir(parents=True, exist_ok=True)
    for node_id, url in (res.get("images") or {}).items():
        if url:
            download(url, folder / f"{todo[node_id]}.svg")
    print(f"  saved {len(todo)} SVGs to {folder.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
