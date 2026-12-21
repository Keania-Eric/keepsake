# Status

_Keep this short. Overwrite stale lines rather than appending a history._

**Phase:** 4 (screens), approved 2026-12-19. Built: 01 Welcome, 02 Home, 02a tour prompt, 03 Pick photos, 04 Building your book, 05 Name your book, 06 Your book + 06a More menu, 07/07b/07c Pick a cover, 08 Format & cover, 09–09l Edit a spread, 10–10f All pages, 11/11a/11b Preview, 12–14a Checkout, 15–15c Order tracker. I1–I9 Sign-up, T1–T4 Tour. `tool/figma_diff.py` built (see design/README.md). Final gate passed 2026-12-21, and the 5 ui-reviewer majors are fixed. **Backend started:** git repo created, and `openapi/` auth spec 0.1 drafted (see openapi/README.md). Name comes from checkout (decided). Framework: Laravel Go (decided), docs cached in `reference/laravel-go/` (68 pages, 2026-12-21). Go 1.27.5 installed in `~/.local/go` (on PATH via ~/.bashrc); Laravel CLI 0.3.0. `backend/` scaffolded 2026-12-21 (Laravel Go v0.4.0, module `app`, Go 1.27.5; Inertia + React for the CMS). Postgres 16 runs in Podman (`keepsake-pg`); migrations ran; vet is clean and the starter tests pass; `laravel dev` serves :8000. Setup is in backend/docs/SETUP.md. **Auth endpoints built 2026-12-21** (all 5 operations under `/api/v1`: codes, verify, Apple/Google ID tokens, /me, logout); 16 feature tests (plus 8 forged-token cases) and a contract check (`openapi/check.py --responses`, see openapi/README.md) pass. Local sign-in codes are printed in the `laravel dev` log. **Next: SMS/email providers (open); Apple/Google client IDs once the app has them; the books/photos spec. The orders spec must set `user.name` on the first order. **App connected 2026-12-21:** `env/local.json` sets `API_BASE_URL` (no file = mocks); `HttpAuthRepository` + `flutter_secure_storage` session; `SignInGuard` protects every route after Pick with the sign-up sheet; sign-up shows server errors. 278 tests pass; checked live on web (`keepsake-web-api`, :8081). **Apple/Google sign-in wired 2026-12-21** (`sign_in_with_apple`, `google_sign_in`, `crypto`); compiled for web only (no Android/iOS toolchain on this machine). **Next:** account setup in env/README.md (Apple capability, Google OAuth clients, Info.plist URL scheme, backend client IDs), then a device test; books/photos/orders still mock.** **Orders and Paystack 2026-12-21**: API 0.3 (`POST /orders`, `GET /orders/active`, `POST /orders/{id}/confirmations`, Paystack webhook) built and contract-tested; the app's `HttpOrderRepository` takes payments through `paystack_flutter_sdk` (alpha) on iOS/Android and Paystack's checkout page on web, in the same tab, returning into 14 with a "Payment received" toast (backend `APP_WEB_ORIGINS`). 13 lost its card fields (logged) and needs an email. Verified live only up to the 503 without keys; a real test payment needs `PAYSTACK_SECRET_KEY` in backend `.env` and `PAYSTACK_PUBLIC_KEY` in `env/local.json`. Order stages after printing wait for the admin CMS. **Account name 2026-12-21**: `PATCH /me` built and contract-tested; the first "For me" checkout names a phone/email account (gifts and the tour don't). **Books/photos API 0.2 built and connected 2026-12-21**: with `API_BASE_URL` set the app uses `HttpBookRepository`/`HttpPhotoRepository` (photos upload in the background after Add and resume on the next launch; the tour stays on the mock). On iOS/Android 03 Pick reads the phone's library through `photo_manager` (`data/photos/`); web and tests keep the bundled demo photos, which also stand behind the tour prompt and in the tour. Photos are drawn through `core/utils/photo_image.dart` (bundled, `device:<id>`, or a signed URL for another phone's photos). Not yet run on a device (no Android SDK or Xcode here). Gaps: no Settings button or auto-retry after photo access is refused; videos and Live Photos are left out. Not yet verified live: saving edited spreads from the editor (covered by tests). Open: production bucket, reverse geocoding, a photo-library package, thumbnails, print size, error states for failed book calls (openapi/README.md). 
**Last updated:** 2026-12-21 (orders + Paystack committed `9a58ba2` and pushed; admin CMS planned)

## Done
- Claude Code setup: `CLAUDE.md`, skills (`figma-to-flutter`, `visual-validate`), agents (`figma-analyst`, `ui-reviewer`), docs.
- Flutter 3.50.3 stable / Dart 3.14.3 at `~/development/flutter`, on PATH via `~/.bashrc`.
- Phase 1 scaffold: project `keepsake`, bundle ID `com.keepsake.app` (Android + iOS). Packages `material_ui`, `go_router`, `provider`, `flutter_svg`. Strict lints. Folder skeleton. `KeepsakeApp` + `appRouter` + bare `AppTheme`.
- Test harness: `test/flutter_test_config.dart` (loads bundled fonts), `test/helpers/golden.dart` (`pumpGolden`, `expectNoOverflow`). Both are proven: goldens render at 375×812, and the overflow check fails on a real overflow.
- Gate (Phase 4, 01–09): format and analyze clean, 260 tests pass (22 component + 60 screen goldens). ui-reviewer: Phase 3, 04, 05 and 06 passes, no blockers.
- Phase 4 foundation: `core/router/` (named routes, `pushPage` transition, `PendingScreen` for unbuilt routes, gallery debug only); `data/` models `Book`, `SpineDesign`, `Order` + `MockBookRepository` / `MockOrderRepository` (injected clock); `core/utils/` `view_state.dart`, `formatters.dart`; `test/helpers/screen.dart` (`pumpScreen`, `expectScreenFits`, `fixedClock`).
- Phase 2 (2026-12-19): Figma MCP used 3 calls this month (`create_session`, `get_metadata`, a failed `get_variable_defs`). After that we switched to the REST API (`tool/figma_fetch.py`, 5 calls).
- Cached: `design/raw/file.json` (all 4 pages), handoff and design-guide text outlines, `design/screens/` (60 × 1x + @2x, cropped to 390×844), `raw/image_fills/` (49 originals).
- Written: `design/INDEX.md` (screens, flow, features, component inventory, open questions) and `design/tokens.md` (colour, type, spacing, radius, elevation, motion).
- Assets: 20 icons in `assets/icons/`; 7 covers + 7 spines at 1x/2x/3x in `assets/images/books/`; `flag_ng`, `tour_glove` (1x/2x/3x). Fonts include Noto Sans/Serif fallbacks for ₦ and ″.
- Fonts: DM Sans (variable) and Instrument Serif, regular + italic, in `assets/fonts/` and registered in pubspec. `test/fonts_test.dart` checks loading and the weight axis. Gate: format and analyze clean, 6/6 tests pass.

## Blocked / needs user
- [ ] Optional: revoke the Figma token once Phase 2 is approved (a re-fetch needs a new one).
- [ ] Optional: Android Studio + SDK for emulator or device runs. Not needed for analyze, tests or goldens.
- [ ] Optional: `.claude/settings.json` allowlist for `flutter analyze/test`, `dart format` and `visual_diff.py`. Auto mode blocked Claude from writing it.

## Next
- **Roadmap (user, 2026-12-21):** 1) build the admin CMS MVP below; 2) end-to-end test of app + CMS; 3) security checks; 4) install native builders (Android SDK / Xcode) and test on devices.
- **Admin CMS MVP** (Laravel Go + Inertia in `backend/`; read `reference`/docs `inertia.md`, `authentication.md`, `authorization.md` first). Agreed with the user:
  - Look: the app's linen paper background, brown lettering, same fonts and colours (port `core/theme` tokens to CSS). No Figma: get the orders list approved before the rest.
  - Transactions: no ledger screen. Each order shows its payment (status, amount, method, paid at, Paystack reference linking to the Paystack dashboard). Refunds are done in Paystack; the admin can cancel before printing and record the refund.
  - Printing is the **own bindery**: a job pack per order = printable job sheet (edition, title, format, linen, pages, spine, cover, every spread with layout/slots/captions), zip of photos **pre-cropped** to the customer's framing named in page order (+ originals), packing slip (no price when a gift hides it), print warnings.
  - **Prices are editable (MVP):** softcover, hardcover (32 pages), each extra 2 pages, Lagos delivery + wording, elsewhere delivery + wording, naira per USD. 32 included pages stay fixed. One server price list with change history; confirm old → new with a worked example. New public prices endpoint (contract first) read by the app at start (08, 12, 13, 13a); mocks keep today's figures. placeOrder sends the total the buyer saw; on a mismatch the server refuses, the app reloads prices and shows the new total. Replaces `Quote` constants, `FormatViewModel` prices and `actions.Price`.
  - Support: back the 15b Help sheet: WhatsApp and phone numbers + hours as admin settings; customers change the address in the app until dispatch, staff can too (logged); "Report a problem" → admin support inbox (open / in progress / resolved, internal notes).
  - **Done 2026-12-21:** step 1 (sign-in, left sidebar, dashboard, orders list) and step 2 (order page, stages one step at a time with undo, arrival date, history). Added at the user's request: team roles (admin / staff) and email invitations. See backend/docs/SETUP.md "Admin". Step 3 done: prices edited in the admin (history, confirm with worked examples), public `GET /prices`, the app reads them on 08/10/12/13 and Pay sends the total shown (409 price_changed → reload and show the new total). Step 4 done: job pack (job sheet + packing slip page, photo zip cropped for print on the server; the app now uploads HEIC as full-size JPEG). Step 5 done: support (contact settings, inbox with status and notes, address changes by customer or staff, logged); the app's 15b rows now open WhatsApp, the dialler, an address sheet and a report sheet. Step 6 done: the buyer is emailed when the book ships, arrives, gets a new arrival day or a new address (buyer only, gifts stay a surprise; each email is in the order history). Customers added at the user's request (read-only list and page per customer). **CMS MVP done.** **E2E walkthrough 2026-12-21** (web build + admin, Paystack test mode): sign-in by email code, 20-photo book, gift checkout, payment, job pack, Binding/Shipping/Delivered with all buyer emails, address change and problem report from the app, report resolved in the admin. Fixed: demo delivery data prefilled for real customers; Welcome instead of Home on return; Paystack email refusal shown as "payments unavailable" (and not logged); tracker wording after a step. **Follow-ups done 2026-12-21:** 08 → All pages; one blank spread added at the end; empty frames block ordering (06 item, 11 card, 409); 14 says "we'll email you"; bindery peek demo-only; bindery job numbers; print PDFs (pages + cover) on the job sheet. **Open:** bindery spec for trim/bleed/cover wrap (pages are square, the cover portrait); print-resolution cover art; the title page's demo dedication still shows in the app (needs a field or removal); Figma 15's "We'll share the rider's name and number". **Security checks (step 3), started 2026-12-21.** 1/4 access control: done. `backend/tests/feature/access_test.go` tries every book and photo route with another customer's token (404) and signed out (401), checks their lists, rejects another customer's photo in spreads or the cover (422), and opens every admin route as a customer (403) and signed out (redirect to sign-in). No hole found; planted holes are caught. 2/4 secrets: done. No real key (APP_KEY, Paystack secret, Figma token) is in any of the 19 commits or in the built admin or web app; the app's config holds public values only; staff passwords, sign-in codes, API tokens and invite links are stored hashed and never serialised. Tightened the root `.gitignore` (any `.env`, keystores, Firebase config, sqlite) and added production settings to `backend/docs/SETUP.md`. 3/4 untrusted input: done. Fixed: image bombs. A small file claiming huge dimensions made the print builder allocate gigabytes; photos over 210 MP (JPEG) or 60 MP (PNG) are now refused at upload and before any decode (`printfiles.CheckSize`). Already sound, now tested: real file type checked from the bytes, customer text escaped in emails (`html/template`) and the admin (React), Paystack webhook signature (timing-safe, 5-minute window, replay tested), return_url exact-origin check. Known: a refused photo stays pending and the app retries it each launch; no phone shoots that large today. 4/4 abuse limits: done. Fixed a race: 20 guesses sent at once let 6–7 through instead of 5; the guess is now counted before it's checked, in one statement. New limits (rate-limiting.md): sign-in codes 5 an hour and 10 a day per contact (a new code resets guesses, so at most 50 guesses a day at one account), 30 an hour and 100 a day per network, 2,000 an hour in all (SMS bill); verify and social sign-in 60 an hour per network; new books and copies 20 a day per customer; order attempts 20 an hour. Network limits are generous because Nigerian mobile networks share IPs. Contract 0.7.0. **Step 3 (security checks) complete.** Next: step 4, native builds and device testing.
  - Before launch: set `MAIL_MAILER=resend`, `RESEND_API_KEY` and `MAIL_FROM_*` (a verified Keepsake sender) in the server's env. `APP_NAME=Keepsake` is set. SMS is later (Termii or Telnyx), added beside the email in `actions.TellBuyer`.
  - Build order: (1) staff sign-in (separate staff accounts, invite only, one role) + orders list; (2) order detail + stages Printing → Binding → Shipping → Delivered with dates (drives the tracker); (3) prices; (4) job pack; (5) support; (6) customer updates by SMS/email when it ships.
  - Open: SMS provider (email is Resend); more than one staff role; bindery peek photos on the tracker (cheap now; user to say if MVP).
- Design questions answered (INDEX.md): mock sign-up/payment, custom picker on demo photos, book fonts bundled (Liberation Serif = Classic, Caveat = Handwritten; `test/fonts_test.dart`), 3D flip without a package, landing page after the app.
- Next: open; see the remaining minors below. Figma checked 2026-12-21 with `figma_diff.py --check`: unchanged since the 17 Dec cache. [ASSUMPTION]s to review are tagged in DECISIONS.md (05, 06a, 07 Linen, 08 names, 09 tap model).
- Optional: ui-reviewer pass on 01/02; subset the Noto fallbacks (about 1.1 MB saved, needs `fonttools`).

## Known issues
- The Figma file is an html→Figma import of the Framer prototype: generic layer names, per-letter text frames, no Auto Layout. Specs are built from the renders and the handoff notes.
- Live preview is web only (debug `web-server`); no Android SDK. Web rendering is close to, not identical to, a phone. Goldens remain the visual check.
- Goldens render light text slightly heavier and dark text slightly lighter than Figma (test-renderer text gamma). Expect a 2–6% baseline diff on text-heavy crops.
- `AppTypography` must set `fontVariations: [FontVariation.weight(w)]` on DM Sans styles: `fontWeight` alone won't change a variable font.
- Welcome cover PNG (`cover_detty_december`) crops the photo tighter than the Figma render; re-export the cover if it matters.

## Components built
Tokens: `core/theme/` app_colors, app_typography, app_spacing, app_radii, app_shadows, app_motion, app_theme; `core/utils/` context_ext (`context.colors` / `context.text`), assets.
Tools: `tool/figma_node.py` (node spec from cached JSON), `tool/crop_component.py` (Figma reference crop), `tool/review_sheet.py` (review images), `tool/visual_diff.py`. Gallery: `/dev/gallery` (debug only).
| Component | File | Golden vs Figma |
|---|---|---|
| AppPressable (0.97 press) | app_pressable.dart | n/a |
| AppButton primary / secondary / light / disabled, 56 / 52 / 48 | app_button.dart | 2.0 / 2.0 / 2.3 / 0.6% |
| AppPillButton | app_pill_button.dart | 6.0%* |
| AppNavBar + AppNavAction + AppNavIconAction | app_nav_bar.dart | 1.5% |
| AppSegmentedControl (tabs / segmented) | app_segmented_control.dart | 2.0 / 2.6% |
| AppSwitch | app_switch.dart | widget test only |
| AppSheet + showAppSheet | app_sheet.dart | widget test only |
| AppUndoToast | app_undo_toast.dart | 14.6%* |
| Cards: Draft / Score / Checklist / Chapters / Order status | cards/ | 12.9† / 7.0 / 5.9 / 6.7 / test only |
| AppWarningCard + AppPhotoBadge | app_warning_card.dart | 8.6% |
| Choices: layout tile / format card / swatches / type | choices/ | 2.4 / 12.4* / 6.2 / 2.9% |
| Inputs: radio card (card / bank), underline field, phone field | inputs/ | 4.3 / 6.4% · phone: test only |
| AppShelfSpine | book/app_shelf_spine.dart | via 02 Home |
| AppBookThumb (thumb 74 / hero 150 with cover type) | book/app_book_thumb.dart | via 02 / 05 |
| AppIdeaChip (✦ sparkle SVG) | app_idea_chip.dart | via 05 |
| AppStateMessage (empty / failed) | app_state_message.dart | tests only |
| Pages: photo slot, bin, avatar, sheet option | app_photo_slot / app_bin / app_avatar / app_sheet_option | tests only |
| Tour: tip / dialog | tour/ | 15.3* / 12.7%* |
\* Remaining diff is background (linen texture, photo grid behind the scrim) plus text gamma. The light button is now 2.3% with the Google "G" icon.
† No demo photo in the golden's cover window.

## Screens built
Review sheets: `design/review/screen_<slug>.png` (Figma | Flutter).
| Screen | Files | Golden vs Figma |
|---|---|---|
| 01 Welcome | features/welcome/ (`WelcomeShelf`) | 6.7% (text gamma, cover crop) |
| 02a Quick tour prompt | features/picker/widgets/tour_prompt.dart, features/tour/tour_controller.dart | 3.5% |
| 03 Pick photos | features/picker/ (`PickerViewModel`, `PickerBar`, `PickerTile`), core/theme/app_system.dart | 4.2% (Figma annotation pill, home bar) |
| 04 Building your book | features/building/ (`BuildingViewModel`, `BookAssembly`, `BookAssemblyLoop`, `BookPage`, `BuildingProgressLine`), core/theme/app_book.dart | 4.4 / 5.8 / 5.1% (chapter states by design, status/home bar, text gamma) |
| 05 Name your book | features/name/ (`NameViewModel`, `NameContent`, `NameTitleField`, rename mode); core `AppIdeaChip`, `AppStateMessage`, `AppBookThumb` hero geometry | ~6% above the keyboard line (now sand cover vs Figma sage, text gamma); full frame higher because the OS keyboard isn't drawn |
| 07 Pick a cover (07b/07c) | features/cover/ (`CoverViewModel`, `CoverCarousel`, `TemplateDetails`, `TemplateStrip`); core `AppCoverFace`, `AppCoverBook`, `AppFillOrScroll`, segmented `compact`; `features/shared/DraftViewModel` | 12.1 / 11.1 / 9.3% (Linen drawn as espresso cloth vs Figma's cream, photo crops) |
| T1–T4 Tour | features/tour/ (`TourController` stages, `TourLayer`/`TourTarget`, `TourModal`); core/widgets/tour/ `AppTourSpotlight`; demo rollback in repos | T1 6%, T2 8%, T4 5%; T3 31% (Figma card offset) |
| I1–I9 Sign-up | features/sign_up/ (sheet over Pick: start, phone/email, code, connecting, done); `AuthRepository`; Home avatar + account sheet | 1–6% |
| 15–15c Order tracker | features/track/ (`TrackViewModel` + steps, `Timeline`, `TrackRide`, `BinderyPeekCard`/viewer, help sheet); /track?from=order | 9–12%; 15c 31% (Figma mid-transition) |
| 12–14a Checkout | features/delivery/, payment/, placed/; data `checkout.dart` (DeliveryDetails, PayMethod, Quote), OrderRepository place/delivery/contact | 12 4–6%, 13 7–13%, 14 9–12% |
| 11, 11a, 11b Preview | features/preview/ (`PreviewViewModel` + leaves, `FlipBook`, `LeafView`, `ReadyPanel`, `PeekPanel`, leave sheet); /preview?peek=1 | 16–17% (cover colour) |
| 10–10f All pages | features/pages/ (`PagesViewModel`, `PagesGrid`, `SpreadThumb`, `BinTarget`, `PagesFooter`, `RemoveSheet`) | 17–27% (mock spread contents) |
| 09–09l Edit a spread | features/edit/ (`EditViewModel`, `SpreadPager`/`SpreadCanvas`, `PageCanvas`, `CropOverlay`, Layout/Adjust/Caption panels, `AddPhotoSheet`); data `Spread`/`BookPage`, `MockSpreads`; tile `title`/`small` | 6–13%; 09b 23%, 09c/09i ~31%, 09e ~39% (keyboard, sheet) |
| 08 Format & cover | features/format/ (`FormatViewModel`, `FormatBookRender`, `DetailRow`, `FormatFooter`) | 6.8% |
| 06 Your book + 06a More menu | features/book/ (`BookViewModel`, `BookContent`, `ChapterStrip`, `MoreMenu`); `AppBookThumb` large geometry, ring ticks | 5.5 / 5.1% (strip photo crops, text gamma) |
| 02 Home · Your shelf | features/home/ (`HomeViewModel`, `HomeShelf`), core/widgets/book/app_shelf_spine.dart | 5.8% (text gamma) |



## Final gate (2026-12-21)
- Format clean, analyze clean, 261 Flutter tests + 3 tool tests pass. All 60 screens have review sheets in `design/review/screen_*.png`.
- ui-reviewer (partial pass; it covered 09b/c/e/i, 05, 10a/b, 11 and T3 in depth): **ship after fixes**, no blockers.
- Rejected: nav title should be 15 pt. Figma uses 13.5/18.9 on every nav bar except 09e.
- Majors fixed (2026-12-21):
  - 09e: the sheet is a fixed 470 pt (top y=374) with a scrolling grid, and the soft chip shows only on a lone photo.
  - 10a/10b: `DragGhost` sits under the bin, so the active bin is visible.
  - 09c/09i: rows match Figma within 1 pt, Style is back above the keyboard, and the caption has a blush mark while editing.
  - 09b: helper, sheet, Zoom, Swap and Done are within 2 pt of Figma.
  - 11: the fold uses the cloth colour. The cover follows the user's choice (logged).
- User request: zoom and pan stay inside the photo frame (09b), and zooming out re-clamps the pan.
- Minor, open: T3 glove placement; a few `sN + k` offsets left in `caption_panel.dart`; edit files split 2026-12-21 (`caption_controls`, `page_blocks`, `editor_body`); all under 300 lines. The 09b "0 left" is mock data, since the demo book uses every photo. Not yet reviewed individually: 07, 08, 12–15, I1–I9, T1/T2/T4. Their diffs are 1–13% except 15c (logged).
