# Keepsake API contract

`openapi.yaml` is the contract between `mobile/` and `backend/`. Write it first; both sides are tested against it.

- `paths/<area>.yaml` holds the operations for one area (auth, books, orders, photos). `components/` holds the shared schemas and responses.
- Each operation's `x-repository` names the Dart interface method it serves (`AuthRepository.verify`), or a list when one endpoint serves several (`[BookRepository.save, BookRepository.saveTitle]`). Endpoints are derived from those interfaces and their models, never invented.
- Enum values are the Dart enum names in snake_case (`fullBleed` → `full_bleed`).
- JSON uses snake_case. Phones are E.164 (`+2348120001122`); the app formats them for display.
- Auth uses opaque bearer tokens (`Authorization: Bearer …`). The server stores only a SHA-256 hash.
- Check offline after every change: `python3 -I openapi/check.py`. It verifies that refs resolve, examples match their schemas, and every `x-repository` exists in Dart.

## Status
| Area | Spec | Backend | App repository |
|---|---|---|---|
| Auth (I1–I9) | 0.1 | built, contract-checked (13 responses) | connected |
| Books, photos (02–11) | 0.2 | built, contract-tested | connected (bundled demo library) |
| Orders and Paystack (12–14, Home tracker) | 0.3 | built, contract-tested | connected; needs Paystack test keys to take a payment |
| Prices (08, 10, 12, 13, 13a) | 0.4 | built, contract-tested; edited in the admin | connected; keeps the last list offline (launch prices before any) |
| Support and address changes (15b) | 0.5 | built, contract-tested; inbox and settings in the admin | connected; WhatsApp and phone open outside the app |
| Empty photo frames (06, 13) | 0.6 | `PrintCheck.empty_slots`; placeOrder 409 while a frame is empty | connected |
| Abuse limits (security) | 0.7 | 429 on startDraft, duplicateBook (20 a day), placeOrder (20 an hour), connectProvider; sendCode also 5 an hour and 10 a day per contact; confirmPhotoUpload 422 over the pixel limit | connected |
| Checkout prefill (12, 12a, 13) | 0.8 | `GET /checkout-details`: newest paid delivery of each kind (gift note left out) and the newest receipt email; contract-tested | connected; used only when the phone has nothing saved |

## Contract check against the backend
`backend/tests/feature/contract_test.go` produces every documented response of each implemented operation. Record them, then validate:
```
cd backend && CONTRACT_OUT=/tmp/keepsake-contract go test -count=1 ./tests/feature -run Contract
cd .. && python3 -I openapi/check.py --responses /tmp/keepsake-contract
```
It fails when a status isn't documented, a body doesn't match its schema (User and Session refuse unknown fields), or a documented response of a recorded operation was never produced. Add a contract test for each new area.

## Books and photos (0.2)
Decided 2026-12-21: the **server** does the smart work (chapters, title ideas, print check, first layout) from the photo metadata sent when the draft starts, and photos **upload in the background from 03's Add** through signed storage URLs (`POST /photos/{id}/upload` → storage → `POST /photos/{id}/uploaded`). Spreads are saved whole with the book's `revision`; a stale revision gets 409. The tour demo stays in the app.

Open questions:
1. **Storage.** Which production bucket (S3, Cloudflare R2, Laravel Cloud…)? Development needs none: the built-in `local` disk signs uploads too (filesystem.md, Temporary URLs), served by the API at `/storage/private/local`.
2. **Place names.** Chapter titles and title ideas need reverse geocoding of photo locations. Which service (cost and privacy differ)? Until then they use dates only ("20 Dec", "December 2025"); locations are already stored.
3. **Reading the phone's library.** Resolved 2026-12-21: `photo_manager` on iOS and Android sends each photo's date, size and location and uploads the original (JPEG, HEIC, PNG; other formats as JPEG). The web build keeps the bundled demo photos.
4. **Display images.** `Photo.url` is the original. Thumbnails for the editor and shelf are left for later.
5. **Print size.** The designs give none. The soft-photo check assumes 8 in square pages at 250 DPI (`backend/support/bookmaker`); confirm with the printer.

## Open questions (auth)
1. ~~Name after phone or email sign-up~~ **Decided 2026-12-21:** use the checkout name. `name` stays null until the first order delivered "For me"; the app then sets it with `PATCH /me` (`updateName`, added 2026-12-21). A gift's delivery name is the recipient's, so it never names the account. The app shows the contact while it is null.
2. **Code channel and provider.** SMS for phones and email for addresses. Which SMS and email providers to use is still to be decided. Laravel Go ships a Telnyx SMS sender and SMTP-style mailers, so choosing one is configuration (`SMS_SENDER`, `MAIL_MAILER`). Both log in development.
3. ~~Framework~~ **Decided 2026-12-21:** Laravel Go. Token issuance and the ID-token check are ours to build, as the spec defines them.

Scope: this contract covers the mobile app's JSON API only. The admin CMS is server-rendered (Inertia) inside `backend/` and is not part of this spec.
