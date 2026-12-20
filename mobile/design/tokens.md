# Design tokens

**Source:** Design Guide page › `78:40443` "01 · Foundations" (Developer Handoff), fetched 2026-12-19 via REST (`raw/file.json`, `raw/design_guide_text.txt`).
**Authority:** Foundations supersedes the older "Keepsake design guide" v1 frame (`78:40193`), whose colour hexes and type scale differ (for example ink-muted `#6B665F`, Display 44/46). Usage counts across the 60 live screens agree with Foundations.
Colours are bound to Figma variables (collection "Keepsake Color"; 1,428 bound fills). The REST variables endpoint is Enterprise-only, so the names below come from the swatch labels.

## Colour → `AppColors`
| Figma name | Value | Use | Dart token |
|---|---|---|---|
| Ink | `#1C1C1C` | Primary text, primary buttons, selected borders | `ink` |
| Text/Secondary | `#6B6862` | Body copy, meta | `textSecondary` |
| Text/Muted | `#55524C` | Secondary labels on cards | `textMuted` |
| Text/Tertiary | `#8C8880` | Field labels, counters | `textTertiary` |
| Text/Disabled | `#A9A59D` | Queued / unavailable | `textDisabled` |
| Accent | `#C4532F` | Terracotta: status labels, issues, tour labels, destructive | `accent` |
| Accent/Tint | `#F6DCD0` | Warning card background | `accentTint` |
| Peach | `#FFB892` | Tour spotlight ring and glow | `peach` |
| Surface/Paper | `#F2F1ED` | Screen background (+5% linen texture) | `surfacePaper` |
| Surface/Sheet | `#F6F4F0` | Bottom sheets, editor panel | `surfaceSheet` |
| Surface/Card | `#FFFFFF` | Cards, active tab pill, tip card | `surfaceCard` |
| Surface/Sunken | `#EEEBE5` | Layout tiles, inactive chips | `surfaceSunken` |
| Line/Strong | `#D8D2C6` | Progress track, to-do segments | `lineStrong` |
| Line/Default | `rgba(0,0,0,0.12)` | Card borders, dividers | `lineDefault` |
| Tile/Placeholder | `#CFCAC0` | Empty photo slots | `tilePlaceholder` |
| System/Blue | `#2F7CF6` | Native photo picker only | `systemBlue` |
| Cover/Sand | `#D9CFBD` | Book cover shade | `coverSand` |
| Cover/Terracotta | `#C2512F` | Book cover shade | `coverTerracotta` |
| Cover/Espresso | `#4A2E22` | Book cover shade | `coverEspresso` |
| Cover/Sage | `#8A9B78` | Book cover shade | `coverSage` |
| Cover/Charcoal | `#3A3A3A` | Book cover shade | `coverCharcoal` |

Component-level values stated in the handoff (not swatches; add as tokens when the component lands):
- Sign-up sheet `#F7F5F1`, slot dashed border `#D9A28C`, slot fill white 60%, bin glow terracotta 65%.
- Book rendering: page-edge cream `#EDE6D8` and taupe `#C9BFAE`.
- Shadow tint `rgb(40,30,20)` (`#281E14`) on all elevations.

## Typography → `AppTypography`
Families: **Instrument Serif** (display, titles, captions on the book) and **DM Sans** (UI). Sizes are in pt (= lp). Line height in Flutter = lh / size. Letter spacing = % × size.

| Figma style | Family · weight | Size / LH | Tracking | Dart token |
|---|---|---|---|---|
| Display/XL | Instrument Serif 400 | 41 / 41.8 (Foundations says 44; screens use 41.8) | −1.5% | `displayXl` |
| Display/L | Instrument Serif 400 | 30 / 31.5 (Foundations says 34; screens use 31.5) | −1.5% | `displayL` |
| Title | Instrument Serif 400 | 23 / 28 | −1.5% | `title` |
| Title/S | Instrument Serif 400 | 21 / 26 | −1.5% | `titleS` |
| Caption/Serif | Instrument Serif *Italic* 400 | 17 / 22 | 0 | `captionSerif` |
| Button | DM Sans 600 | 16.5 / 20 | −1% | `button` |
| Body/L | DM Sans 400 | 16 / 22 | 0 | `bodyL` |
| Nav title | DM Sans 500 | 15 / 20 | 0 | `navTitle` |
| Body | DM Sans 400 | 15 / 22 | 0 | `body` |
| Body/S | DM Sans 400 | 13.5 / 19 | 0 | `bodyS` |
| Label | DM Sans 400 | 12.5 / 17 | 0 | `label` |
| Caption | DM Sans 400 | 11.5 / 16 | 0 | `caption` |
| Eyebrow | DM Sans 500 | 11 / 14 | +12%, uppercase | `eyebrow` |

The screens also use sizes outside the scale: DM Sans 22/28.6 (312 nodes) is the mocked iOS keyboard, which is not built because the system keyboard replaces it. 11/13.2 at 600 (220), 13/16.9, 15/19.5 and Instrument Serif 31/40.3 (sign-up titles), 19 italic, and so on. Map each to the nearest style per screen and log a new token only if it repeats. Note that the Figma file's own 8 text styles (Display, Title, Heading, Body, Body Medium, Label, Caption, Overline) are remote library styles that match the **old** v1 scale; ignore them.
Book type choices (not UI fonts): `Caveat` is the "Handwritten" caption option (09c, 09i). `Times New Roman` is the "Classic" sample "Aa" in 08. See the open questions in INDEX.md.

## Spacing → `AppSpacing`
4 pt scale: `space/4, 8, 12, 16, 20, 24, 32, 40, 56` → `s4 … s56`.
Grid: 4 columns, margin 24, gutter 16 (column 73.5). Baseline 8 pt.
Safe areas: top 54 (status bar), bottom 34 (home indicator); use `SafeArea`, not constants. Primary buttons sit 40 pt above the home indicator.
Sheets: content inset 16 (editor) or 24 (modal sheets). Card padding 16. Section gaps 24–40.
Nav bar: 44 high; back/close 24 icon at x 16; title centred; action right at 16.

## Radius → `AppRadii`
| Figma | Value | Use |
|---|---|---|
| radius/xs | 3 | Photo thumbs, spread tiles |
| radius/sm | 6 | Small thumbs, chips in grids |
| radius/md | 12 | Cards, fields |
| radius/lg | 14 | Layout tiles, tool buttons, toast |
| radius/xl | 20 | Tour tip card |
| radius/2xl | 24 | Modal card |
| radius/sheet | 28 | Sheet top corners; 56-high pill buttons |
| radius/full | 999 | Pills, swatches, avatars |
Photos inside the book have square corners (radius 0).

## Elevation → `AppShadows` (shadow colour `rgb(40,30,20)` unless noted)
| Figma | Layers (colour · x y blur spread) | Use |
|---|---|---|
| elev/hairline | black 6% · 0 1 2 | Pills, small cards |
| elev/card | 18% · 0 2 3; 12% · 0 6 12 | Raised cards, tip card |
| elev/book | 16% · 0 2 3; 13% · 0 12 22; 8% · 0 26 44 | Books and covers |
| elev/print | 35% · 0 6 14 −8 | Spines, mounted prints |
| inset/pressed | rgb(70,50,25) 16% · 0 1 2 inset; white 70% · 0 −0.5 0 inset | Mount windows, pressed wells |
| bin | 40% · 0 8 22 −8 | Drag-to-remove bin (idle) |
Flutter's `BoxShadow` has no inset; implement inset/pressed with a custom painter or a gradient overlay.

## Motion → `AppMotion`
| Name | Spec |
|---|---|
| screenPush | 420 ms, cubic (0.32, 0.72, 0, 1). New screen slides 100% → 0; old one moves to −28% |
| coverSwitch | Crossfade, no slide |
| appear | 350 ms tweens, short staggered delays |
| press | Scale 0.97 over 80 ms, on every tappable element |
| sheet | Slide up 300 ms; backdrop fade 250 ms; actions run 280 ms after close |
| modalCard | Backdrop 180 ms; card rises 12 pt over 220 ms, cubic (0.2, 0.8, 0.2, 1) |
| selectionBadge | Spring pop from scale 0.2 |
| leafTurn | 900 ms 3D page turn with shading, sheen, cast shadow |
| scoreRing | Count up, cubic (0.22, 1, 0.36, 1); pulse to 1.1 at 50 and 100 (350 ms) |
| tourSpotlight | Hole moves 200 ms; peach ring rotates every 2.6 s (linear); glow breathes every 2 s |
| pageDrag | Hold 260 ms to pick up; slots reflow 240 ms; count rolls 220 ms |
| undoToast | Rises 8 pt in 180 ms; hides after 4.5 s |
| bookBuild | Pages drop 80 ms apart; spine thickens with the count |
| lockIn | 1.02 scale pulse + soft haptic |
The v1 guide also says "Ease out, 240 ms" as default and "Sheets 320 ms spring (damping 0.9)". Foundations overrides this with the values above.

## Icons
Stroke 1.3–1.5 pt, Ink, in 16–24 pt boxes. 14 named icons exported to `assets/icons/*.svg`. The remaining icons are unnamed `Icon` frames inside the screens (176 instances); export them per component in Phase 3.

## Textures
Surface/Paper has a 5% linen texture. Cover linen is a texture image at Multiply 45%; pages use paper texture at Multiply 55%. Originals are in `raw/image_fills/` (unsorted, keyed by imageRef). They get named into `assets/images/` in Phase 3.
