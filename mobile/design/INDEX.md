# Design index

**File:** `2lfbAuSkCVRRffT5LwgGd1` "Mobile App", last modified 2026-12-17. Fetched 2026-12-19 via the REST API (`tool/figma_fetch.py`). Full JSON: `raw/file.json` (36 MB, git-ignored).
**Pages:** `0:1` Keepsake v1 (screens) · `4:181` Developers Handoff (per-screen notes, text in `raw/handoff_text.txt`) · `1:1479` Design Guide (Foundations, Components & states, spread layouts; text in `raw/design_guide_text.txt`) · `111:203` Landing Page (out of scope).
**Frame size:** 390×844 for every screen. Reference renders: `screens/<slug>.png` (1x) and `<slug>@2x.png`.
**Source:** the screens were imported from the live Framer prototype. Layers are generic (`Container`, `Paragraph`), headlines are split into per-letter frames, and there is no Auto Layout. Read the layout from the renders and the handoff notes, not from the layer tree. The handoff itself says to "use stacks in code with the spacing shown in each frame".
**Tokens:** `tokens.md`.

## Screens (live, 60)
Exits come from the note under each frame on the canvas.

| Screen | Node | Exits |
|---|---|---|
| 01 · Welcome | `78:8502` | Make your first book → /pick |
| 02 · Home: your shelf | `78:8641` | Draft → /your-book · Start a new book → /pick · Order card → /track |
| 02a · Quick tour prompt | `78:8746` | Show me around → tour starts · No thanks → picker |
| 03 · Pick photos | `78:8920` | Add → /building · Cancel → back; Add → sign-up (row I, I1) for anyone not signed in. The tour skips it. |
| 04 · Building your book (start) | `78:9085` | Auto → /name when finished |
| 04 · Building your book (middle) | `78:9234` |  |
| 04 · Building your book (near end) | `78:9357` |  |
| 05 · Name your book | `78:9509` | Done → /your-book |
| 06 · Your book: print-ready score | `78:9631` | Choose format & cover → /cover · … → More menu |
| 06a · More menu | `78:9744` |  |
| 07 · Pick a cover: Petal | `78:9897` | Use … → /format |
| 07b · Photo wrap: full photo | `78:10089` |  |
| 07c · Photo wrap: photo above title | `78:10281` |  |
| 08 · Format & cover details | `78:10475` | Continue → /edit |
| 09 · Edit a spread: Layout | `78:10583` | Done → /pages |
| 09a · Grid page: one photo selected | `78:10752` |  |
| 09b · Adjust a photo | `78:10906` | Done → back to Layout |
| 09c · Caption | `78:11094` |  |
| 09d · Grid with empty slots (+) | `78:15307` | tap + → 09e Add a photo |
| 09e · Add a photo sheet | `78:15473` | tap a photo → fills the slot · Cancel → back |
| 09f · Pair with an empty slot (+) | `78:15666` | tap + → 09e Add a photo |
| 09g · Photo may print soft | `78:15822` | Swap photo → picker · Keep anyway → hides the card |
| 09h · Text layout | `78:17577` | Caption tab → 09i · Text tile sets a photo-free page |
| 09i · Text page: Caption tab | `78:17740` | Done → back to Layout |
| 09j · Page 1 title selected | `78:17930` |  |
| 09k · Page 1 photo added | `78:18054` |  |
| 09l · Page 1 grid: empty slots | `78:18281` |  |
| 10 · All pages | `78:13499` | tap a spread → /edit · hold + drag → reorder, or drop on the bin → 10c · Done → /preview |
| 10a · Dragging a spread: bin appears | `78:13751` | drop on the bin → 10c · drop elsewhere → reorder |
| 10b · Over the bin: release to remove | `78:14008` | release → 10c |
| 10c · Remove sheet: page or spread | `78:14266` | Only page n → 10d · Both pages → 10e · Cancel → back |
| 10d · One page removed: Undo | `78:14561` | Undo → 10 (page restored) |
| 10e · Spread removed: Undo | `78:14816` | Undo → 10 (spread restored) |
| 10f · At 24 pages: spread removal off | `78:15056` | Only page n → still allowed · Cancel → back |
| 11 · Flip-book preview | `78:11248` | Looks perfect, continue → /delivery |
| 11a · Leave the preview? | `78:11337` |  |
| 11b · Sneak peek (shared link) | `78:11442` | Make your own book → / |
| 12 · Delivery: send as a gift | `78:11552` | Continue to payment → /payment |
| 12a · Delivery: for me | `78:11628` |  |
| 13 · Payment | `78:11698` | Pay → /placed |
| 13a · Paying from abroad | `78:11803` |  |
| 14 · Order placed | `78:11926` | Track my book → /track |
| 14a · Share a sneak peek | `78:11987` |  |
| 15 · Order tracker (from order) | `78:12099` | X → /home |
| 15a · Order tracker (from Home) | `78:12190` | Back → /home |
| 15b · Help sheet | `78:12285` |  |
| 15c · Bindery peek | `78:12418` |  |
| T1 · Tour step on /pick | `78:12525` | Tap the target to advance |
| T2 · Tour step on /edit | `78:12708` |  |
| T3 · Tour step on /pages | `78:12903` |  |
| T4 · That’s the tour | `78:13181` |  |
| I1 · Sign up to save your book | `78:16035` | Comes from 03 · Pick photos → Add. Continue with phone → I2 · Apple / Google → I5 · Use email instead → I6 · Back to photos → 03 |
| I2 · Phone number | `78:16240` | Send code → I4 (enabled at 10 digits) · back → I1 |
| I3 · Phone number filled | `78:16428` | Send code turns ink once 10 digits are in |
| I4 · Enter the code | `78:16616` | 6 digits → “Checking…” → I7 · Resend after 0:30 · back → I2 |
| I5 · Connecting to Apple or Google | `78:16810` | → I7 when connected |
| I6 · Email instead | `78:16980` | Send code → I4 (email) · back → I1 |
| I7 · You’re all set | `78:17163` | Build my book → /building (04) |
| I8 · Home with profile | `78:17348` | TA → I9 · Gift a book (moved left) · Start a new book → /pick |
| I9 · Account sheet | `78:17454` | Sign out → signed out · backdrop → back |

## Flow and routes (from the canvas notes)
Linear, with no bottom navigation. Entry: first run → `01 Welcome`, returning → `02 Home`.
`/` Welcome → `/pick` (03) → sign-up `I1–I7` if signed out (the tour skips it) → `/building` (04) → `/name` (05) → `/your-book` (06) → `/cover` (07) → `/format` (08) → `/edit` (09) → `/pages` (10) → `/preview` (11) → `/delivery` (12) → `/payment` (13) → `/placed` (14) → `/track` (15) → `/home` (02).
Tour (H): `?tour=1`, coach marks on the real `/pick`, `/edit`, `/pages`. It is never saved to the shelf.
Timings stated on the canvas: Undo bar hides after **4.5 s** (10d/10e). OTP resend after **0:30** (I4). Send code is enabled at **10 digits** (I2/I3). At **24 pages**, spread removal is off (10f).

## Proposed feature grouping
| Feature (`lib/features/…`) | Screens |
|---|---|
| `welcome` | 01 |
| `home` | 02, 02a, I8, I9 |
| `picker` | 03, 09e (add-a-photo sheet reuses the picker grid) |
| `auth` | I1–I7 (UI only, mock) |
| `building` | 04 (3 progress states), 05 |
| `book` | 06, 06a |
| `cover` | 07, 07b, 07c, 08 |
| `editor` | 09, 09a–09l |
| `pages` | 10, 10a–10f |
| `preview` | 11, 11a, 11b |
| `checkout` | 12, 12a, 13, 13a, 14, 14a |
| `tracking` | 15, 15a, 15b, 15c |
| `tour` | T1–T4 (overlay on picker / editor / pages) |

## Component inventory (Design Guide › "Components & states" + "New components")
Each is a Figma main component. "From" names the screen it was cut from.
- **Navigation:** Status bar (390×54, from the OS, not built), Nav bar ×3 variants (back+title+more, close, back), 44 high.
- **Buttons:** Primary (ink, 56 high, pill), Secondary (1 px ink border), Pill (34 high, icon + label), Phone/Apple/Google sign-in pills (52 high).
- **Controls:** Tabs (Layout · Adjust · Caption), Segmented (For me · Send as a gift), Switch (51×31), Input / Phone (+234 prefix).
- **Choices:** Layout tiles (Full bleed, Gallery, Pair, Grid, Text; 62 pt), Format card, Cover shade swatches, Type choice (Editorial, Classic, Quiet, Handwritten), Payment method (default / selected).
- **Cards:** Draft card, Order status card, Score card (60 pt print-ready ring), Checklist rows, Chapter rows (done / placing / queued), Print warning / Warning card.
- **Feedback:** Toast / Undo bar (page / spread), Remove bar, Bin (idle / active), Badge / May print soft, Photo slot = Empty.
- **Sheets** (radius 28 top, 36×4 grabber): More menu, Leave preview, Share a sneak peek, Help, Paying from abroad, Remove pages, Add a photo, Save your book, All set, Account.
- **Tour:** Prompt, Tip card, End card, Pointer (glove asset, use as is), spotlight.
- **Book rendering** (shared by Welcome, Home, Building, Cover, Edit, Pages, Preview): Cover, Spine, Page block, Spread, Page / Text, Avatar.
- **Spread layouts** (8×8″): Title page, Gallery (default), Full bleed, Pair, Grid, Hero + two, Panorama, Words. Only 5 tiles appear in the editor (09h).

## Assets
- `assets/images/books/{,2.0x/,3.0x/}{cover,spine}_<book>.png`: the 7 shelf books (uni_final_year, owambe_season, flytime_fest, eko_bridge_nights, detty_december, besties_21st, abuja_roadtrip), rendered from `78:13314`.
- `assets/icons/*.svg`: 14 named icons from Foundations (gift, check_filled, check_filled_small, progress_ring, circle_empty, circle_outline, key_delete, back_chevron, alert, close, preview_light, radio_on, radio_off, status_bar).
- `raw/image_fills/<imageRef>`: originals of all 49 image fills (linen/paper textures, about 30 demo photos, the Welcome background). Name them into `assets/images/` in Phase 3; the demo photos become mock data.
- Still to export (Phase 3, per component): unnamed screen icons, the tour glove pointer, the Nigerian flag.

## Design questions (answered by the user, 2026-12-19)
1. **Sign-up (I1–I7) and payment (13).** **Answer: mock UI**, exactly as in Figma, on mock repos; no real OTP, Apple/Google or Paystack.
2. **Native photo picker (03).** The design mocks the iOS system picker (System/Blue). **Answer: custom grid over bundled mock photos**; a real gallery source can replace the mock repository later.
3. **Book type fonts.** The book's type choices use Caveat (Handwritten) and a serif "Classic" (shown in Times New Roman). **Answer: bundle both.** Classic = Liberation Serif (OFL, metric-compatible with Times New Roman, copied from local system fonts). Caveat: variable font from Google Fonts (`ofl/caveat`), bundled as `caveat_variable.ttf`.
4. **3D page turn (leaf turn, 0.9 s) and page curl.** **Answer: 3D flip with `Transform` perspective, no package.**
5. **Landing Page** (`111:203`): **Answer: build later**, after all app screens.

## Ignore
`78:223` **Archive** (v1 screens from before the prototype, kept for reference) and every `Screen (old…)` symbol. Handoff boards 10a/10b on board E are replaced by board E2. The mocked iOS keyboard in screens is replaced by the system keyboard. The v1 "Keepsake design guide" frame (`78:40193`) is superseded by Foundations.
