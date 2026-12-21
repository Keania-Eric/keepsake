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
| Auth (I1–I9) | 0.1 | built, contract-checked (13 responses) | mock |
| Books, photos (02–11) | 0.2 draft, needs review | — | mock |
| Orders | — | — | mock |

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
1. **Storage.** Any S3-compatible bucket works with Laravel Go's `storage.TemporaryUploadURL` (S3, Cloudflare R2, Laravel Cloud…). Which provider, and MinIO in Podman for local development? The docs only describe signed uploads for S3 and Laravel Cloud, not the local disk.
2. **Place names.** Chapter titles and title ideas need reverse geocoding of photo locations. Which service (cost and privacy differ)? Until then, chapters can use dates only.
3. **Reading the phone's library.** The app needs each photo's date, size and location, and its bytes; today `Photo` is a bundled asset. That needs a photo-library package (e.g. `photo_manager`), which needs approval.
4. **Display images.** `Photo.url` is the original. Thumbnails for the editor and shelf are left for later.

## Open questions (auth)
1. ~~Name after phone or email sign-up~~ **Decided 2026-12-21:** use the checkout name. `name` stays null until the first order, and placing that order sets it from the delivery name. The orders spec must include this rule, and the app shows the contact while it is null.
2. **Code channel and provider.** SMS for phones and email for addresses. Which SMS and email providers to use is still to be decided. Laravel Go ships a Telnyx SMS sender and SMTP-style mailers, so choosing one is configuration (`SMS_SENDER`, `MAIL_MAILER`). Both log in development.
3. ~~Framework~~ **Decided 2026-12-21:** Laravel Go. Token issuance and the ID-token check are ours to build, as the spec defines them.

Scope: this contract covers the mobile app's JSON API only. The admin CMS is server-rendered (Inertia) inside `backend/` and is not part of this spec.
