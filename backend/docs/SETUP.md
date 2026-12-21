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

## Data
The database lives in the Podman volume `keepsake-pg-data`. `podman rm -f keepsake-pg` keeps the volume; `podman volume rm keepsake-pg-data` deletes all data.
