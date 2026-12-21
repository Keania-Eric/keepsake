"""Export the landing page's images (backend/resources/images/landing/) as WebP.

The landing page shows the app's own screens, covers and spines. Its Figma
image fills aren't cached (REST rate limit), so it uses the app captures in
design/screens and the book art in assets/images/books instead.
Usage (from mobile/): python3 -I tool/landing_assets.py
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SCREENS = ROOT / "design" / "screens"
BOOKS = ROOT / "assets" / "images" / "books" / "2.0x"
OUT = ROOT.parent / "backend" / "resources" / "images" / "landing"

# What the phone shows: hero demo loop, then the four features, then "Get the app".
SCREEN_FILES = {
    "build_start": "04_building_your_book_start",
    "build_middle": "04_building_your_book_middle",
    "build_end": "04_building_your_book_near_end",
    "preview": "11_flip_book_preview",
    "edit": "09_edit_a_spread_layout",
    "cover": "07_pick_a_cover_petal",
    "track": "15_order_tracker_from_order",
    "gift": "12_delivery_send_as_a_gift",
    "home": "02_home_your_shelf",
}

PHOTOS = ROOT / "assets" / "images" / "photos"

BOOK_SLUGS = [
    "detty_december",
    "uni_final_year",
    "besties_21st",
    "abuja_roadtrip",
    "eko_bridge_nights",
    "flytime_fest",
    "owambe_season",
]


def save(src: Path, dest: Path, width: int, quality: int = 82) -> None:
    img = Image.open(src).convert("RGB")
    if img.width > width:
        img = img.resize((width, round(img.height * width / img.width)), Image.LANCZOS)
    img.save(dest, "WEBP", quality=quality, method=6)
    print(f"{dest.name}: {img.width}×{img.height}, {dest.stat().st_size // 1024} KB")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, stem in SCREEN_FILES.items():
        save(SCREENS / f"{stem}@2x.png", OUT / f"screen_{name}.webp", 780)
    # The hero's pick screen is drawn in HTML (the 03 capture carries a prototype note).
    for n in range(1, 13):
        save(PHOTOS / f"demo_{n:02d}.jpg", OUT / f"photo_{n:02d}.webp", 240, 80)
    for slug in BOOK_SLUGS:
        save(BOOKS / f"cover_{slug}.png", OUT / f"cover_{slug}.webp", 600, 88)
        save(BOOKS / f"spine_{slug}.png", OUT / f"spine_{slug}.webp", 120, 88)


if __name__ == "__main__":
    main()
