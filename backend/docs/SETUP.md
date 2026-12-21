# Backend dev setup

Laravel Go v0.4.0 (beta), Go 1.27.5, Postgres 16. Framework docs are cached in `../../reference/laravel-go/`.

## One-time
- Go is in `~/.local/go`, put on `PATH` by `~/.bashrc`. The Laravel CLI is in `~/.laravel/bin`.
- Create the Postgres container (Podman, rootless, listening on 127.0.0.1 only, trust auth for local dev):
  ```
  podman run -d --name keepsake-pg -e POSTGRES_HOST_AUTH_METHOD=trust \
    -p 127.0.0.1:5432:5432 -v keepsake-pg-data:/var/lib/postgresql/data \
    docker.io/library/postgres:16
  podman exec keepsake-pg createdb -U postgres laravel
  ```
- `.env` (git-ignored) uses the default `DATABASE_URL=postgres://postgres@127.0.0.1/laravel`.

## Every day (from `backend/`)
- `podman start keepsake-pg`
- `laravel migrate`
- `laravel dev` serves http://127.0.0.1:8000 (app, queue worker and Vite). The `keepsake-api` launch config does all of this.
- `go vet ./...` and `go test ./...`. Tests create their own `laravel_test_N` databases.

## Mobile API
- Routes are under `/api/v1` (see `routes/api.go`). The contract is `../openapi/`, and its contract check is described in `../openapi/README.md`.
- Sign-in codes go out through the log SMS sender or mailer, and with `APP_ENV=local` the code shows in the `laravel dev` output as `Sign-in code (local only)`.
- Apple/Google sign-in needs `APPLE_CLIENT_IDS` (the iOS bundle ID) and `GOOGLE_CLIENT_IDS` (the iOS and Web OAuth client IDs; Android tokens name the Web client) in `.env`, comma-separated. Until they're set, every social sign-in returns 401. App-side setup: `../mobile/env/README.md`.
- Books and photos: the server's chapters, title ideas, layout and print check live in `support/bookmaker` (pure functions, unit-tested). Photos upload straight to the default disk through signed URLs: `FILESYSTEM_DISK=local` stores them in `storage/app/private` (git-ignored) during development; production sets `FILESYSTEM_DISK=s3` and the `AWS_*` values (filesystem.md, S3-compatible disks). The browser build uploads from another origin, so `bootstrap/app.go` lets `HandleCORS` answer `storage/private/local/*` too; a production bucket needs a CORS rule allowing `PUT` from the app's web origin.

- Orders: `POST /orders` prices the draft (`actions.Price`, the same table as the app's `Quote`), saves it as `awaiting_payment` and initializes a Paystack transaction in naira. `POST /orders/{id}/confirmations` and Paystack's `charge.success` webhook (`POST /api/v1/webhooks/paystack`, not part of the app contract) both ask Paystack's verify endpoint and mark the order paid only for the full amount in NGN; the book becomes `ordered` with its edition. Set `PAYSTACK_SECRET_KEY` (and `PAYSTACK_WEBHOOK_SECRET`, the `whsec_` signing secret, once the dashboard has one) in `.env`; without a key, ordering answers 503. For webhooks in development, expose port 8000 with a tunnel and set its URL on the Paystack dashboard; confirmations work without it. The web build sends its own address as `return_url`, so Paystack's checkout page returns the buyer straight into the app (14 · Order placed), which confirms the payment; its origin must be listed in `APP_WEB_ORIGINS` (add the production web app's origin there). Without `return_url`, `callback_url` is the server's `/payments/return` (`handlers/paymentreturns`), a fallback page that confirms the payment; the dashboard's callback URL is never used. Moving an order through binding, shipping and delivered is for the admin CMS (not built).

## Admin (staff)
- `/admin`: Inertia + React pages in `resources/js/pages/Admin/`, styled like the app (linen paper, espresso-brown lettering, DM Sans and Instrument Serif bundled in `resources/fonts/`, colours in `resources/css/app.css` from the app's `app_colors.dart`).
- The team are `users` with a role (`admin` or `staff`) and a password (one `auth.Session` per app, roles on `User`: authentication.md). Admins also manage the team (and later prices and settings); staff run orders and support (`models.ManageStaff`). App accounts never sign in with a password: `models.Users.FindForLogin` finds the team only, and `models.UseAdmin` guards every admin route (`support/staffonly`). Sign-in is throttled (5 a minute per email and IP); signing out clears Inertia history.
- The first admin: `laravel staff:add` (asks for name, email and a password of 12+ characters; run it again to reset a password or get back in). Everyone else is invited from Team: the email holds a one-time link valid 7 days (only its sha256 is stored), and the link is also shown once to the admin to send another way. Accepting sets their name and password and signs them in; an app account with that email keeps its books and orders. Removing someone clears their role and password and ends their sessions. Nobody changes or removes themselves, so an admin always remains. Local development only: `laravel db:seed staff` adds the admin login in `database/seeders/staff.go`; the seeder does nothing outside `APP_ENV=local`.
- Sessions store a UUID `user_id` (migration `2026_12_24_000001`), as users have UUID ids.
- Layout: navigation on the left (`layouts/AdminLayout.tsx`); the hamburger folds it to icons on a computer (remembered in localStorage) and opens it as a drawer on a phone. Items not built yet show "Soon": Support, Customers, Prices, Settings.
- Dashboard (`/admin`, `handlers/admindashboard`): amount made (sum of paid orders' totals, before Paystack fees), paid orders and how many await payment, pending fulfilment (paid, not delivered) by stage, books (and how many ordered), customers (accounts without a staff role); then the five paid orders waiting longest.
- Order page (`/admin/orders/{order}`): the book, delivery (gift note, hidden price), customer, payment (reference to search in Paystack for refunds), arrival date (editable until delivered) and history. Stages move one step at a time, or back one to undo (`handlers/adminorderstages`); every move and date change is kept in `order_events` with who made it.
- Email: sign-in codes, invitations and order updates are queued mail (`mails/`, `resources/views/mails/`); the `laravel dev` worker sends them. Locally `MAIL_MAILER=log` writes them to the log. Production uses Resend (mail.md "Resend"): `MAIL_MAILER=resend`, `RESEND_API_KEY`, and a `MAIL_FROM_ADDRESS` on a domain verified in Resend.
- Prices (`/admin/prices`, admins only, `models.ManagePrices`): softcover, hardcover, each extra 2 pages, Lagos and elsewhere delivery with their wording, naira per US dollar. The 32 included pages are fixed (`models.IncludedPages`). Each save is a new row in `price_lists` (the newest is in force; the rest is the history, with who saved it); saving shows what changes and two worked examples first. The launch prices are the first row, from the migration.
- Every order is priced from the newest list (`actions.CurrentPrices`, `models.PriceList.Total`). The app sends the total it showed (`expected_total`); a different total gets 409 `price_changed` with the new one, and nothing is charged. Paid orders keep their price.
- Job pack (paid orders, any staff): the order page links to **Job sheet and packing slip** (`/admin/orders/{id}/job`, prints the sheet then the slip on its own page) and **Download photos** (`/admin/orders/{id}/photos`, a zip streamed as it's built):
  - `pages/page-NNN-x.jpg`: each placed photo cropped exactly as the editor shows it (fill or fit, zoom, pan, turn, mirror, camera orientation), at 300 DPI trim size with no bleed, white where the photo doesn't reach. Pages are numbered by position, 1 = the title page.
  - `originals/` the same photos as uploaded; `cover/` the cover and wrap photos; `crop-by-hand/` HEIC photos from older app builds (the sheet gives their crop in words).
  - The sheet's "Check first" lists empty slots, missing photos, HEIC files, photos that may print soft (and whether the customer kept them) and a missing spine text. The slip leaves the price off a gift that hides it.
  - Takes about 0.4 s per 12 MP photo (`support/printfiles`, `golang.org/x/image/draw`).
- Print PDFs (job sheet: **Pages PDF**, **Cover PDF**; `/admin/orders/{id}/print/pages` and `/print/cover`, named `job-NNNN-pages.pdf`): every page drawn as the app's editor shows it (frames from `app_page.dart`, captions, title and text pages, the fonts the app bundles), and the front cover in its template (`app_cover.dart`). 300 DPI, one image a page, with a TrimBox inside a 1/8 in bleed; full-bleed photos run into the bleed. Pages are 8 in square; the cover keeps the editor's 210 × 262 face, 8 × 9.98 in. Paper is white, and the editor's paper tint, page shadows and cover sheen aren't printed. HEIC or missing photos print as a grey frame (the sheet lists them). About 4 s and 8 MB for 24 pages (`support/printfiles`: `page.go`, `cover.go`, `pdf.go`; fonts and cover art in `support/printfiles/assets`, copied from the app).
- Job numbers: each paid order gets the next bindery job number (`orders.job`, unique, "Job 0042"), shown first in the orders list, order page and job sheet. The customer's own "No. 005" stays underneath and on the packing slip.
- Empty photo frames: the print check counts them (`empty_slots`, 2 points each) and `POST /orders` refuses a book that still has one (409, names the page).
- Support (the app's 15b Help sheet):
  - **Settings** (`/admin/settings`, admins only, `models.ManageSettings`): the WhatsApp and phone numbers (international, `+234…`) and the lines under them. They start empty, and an empty number hides its row in the app, so set them before launch. Public to the app as `GET /support`.
  - **Support** (`/admin/support`, any staff): "Report a problem" from the app, by status (open, oldest first; in progress; resolved). A report shows the message, the customer's contact, their order, and the team's notes, which the customer never sees. Status changes are logged as notes. The app may send 10 reports an hour per customer.
  - **Address changes**: the customer changes it in the app, or staff do on the order page ("Change address"), while the order is printing or binding. It's free: the price and arrival day stay. Each change is in the order's history, marked as the customer's or the staff member's.
- Customer updates (`actions.TellBuyer`, `mails.OrderUpdate`): the buyer (the checkout email) is emailed when staff move an order to Shipping or Delivered (once each, even if a move is undone and redone), change its arrival day, or when the address changes (by the customer or staff). A gift's recipient is never emailed. Each email is a line in the order's history ("Keepsake, by email"). SMS can be added beside the email in `TellBuyer` once a provider is chosen.
- Customers (`/admin/customers`, any staff, read-only): everyone who signed in to the app (staff excluded), newest first, searchable by name, email or phone, with paid orders, amount spent and last order. A customer's page lists all their orders (unpaid ones too, to spot a stuck checkout), their problem reports, and how to reach them. The order and report pages link to it.
- Built: the whole CMS MVP (sign-in, dashboard, orders and stages, team, prices, job pack with print PDFs, support, customer updates, customers). End-to-end test done 2026-12-21; next: security checks (STATUS.md).

## Data
The database lives in the Podman volume `keepsake-pg-data`. `podman rm -f keepsake-pg` keeps the volume; `podman volume rm keepsake-pg-data` deletes all data.

## Production secrets (checked 2026-12-21)
- Set these in the host's environment, never in git: `APP_ENV=production`, `APP_DEBUG=false` (with debug on, a server error's page shows its message and stack to anyone: deployment.md), a **new** `APP_KEY` (`./app key:generate --show`; not the local one), the Paystack **live** secret key and webhook secret, and the mail API key. `APP_WEB_ORIGINS` lists only the real web app's origin: no localhost, since Paystack may send buyers back to any origin listed.
- Behind a load balancer, set `m.Proxies` in `bootstrap/app.go` to its addresses (deployment.md, middleware.md "Trusting proxies"). Otherwise every visitor looks like the balancer, and the per-network limits (30 sign-in codes an hour) would lock everyone out at once.
- The app (`mobile/env/*.json`) carries only public values: the API URL, Google client IDs and the Paystack **public** key. A secret key there would ship inside every install.
- Before each release, check that git history holds no keys: `git log --all -p | grep -E "sk_live_|sk_test_[A-Za-z0-9]{20,}"` should print nothing.
