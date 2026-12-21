# Keepsake

Printed photo books from your phone.

| Folder | What it is |
|---|---|
| `backend/` | Laravel Go server: the landing page (`/`), the mobile JSON API (`/api/v1`), and the admin CMS (`/admin`). |
| `mobile/` | The Flutter app (Android, iOS, web). |
| `openapi/` | The API contract between the two. |

Day-to-day development is covered in [backend/docs/SETUP.md](backend/docs/SETUP.md), [mobile/docs/NATIVE_BUILDS.md](mobile/docs/NATIVE_BUILDS.md) and [mobile/env/README.md](mobile/env/README.md). This file explains how to run the stack and how to put it on a staging URL for testing.

---

## Run it locally

You need Go 1.27, Node 22.18+, Postgres 16 and Flutter 3.50. From `backend/`:

```bash
cp .env.example .env            # then set DATABASE_URL; leave the Paystack keys empty or use test keys
laravel key:generate             # writes APP_KEY into .env
npm ci
laravel migrate
laravel dev                      # http://127.0.0.1:8000: landing page, API, admin, queue worker, Vite
```

- Admin login for local development: `laravel db:seed staff` (the details are in `backend/database/seeders/staff.go`), or create your own with `laravel staff:add`.
- Sign-in codes appear in the `laravel dev` output while `APP_ENV=local`.
- App against this server: `cd mobile && flutter run --dart-define-from-file=env/local.json` (use `env/android_emulator.json` on the Android emulator).

---

## Deploy to staging

Staging runs the same build as production, but with **test** keys and test data. The backend builds to one binary that serves everything: the landing page, the API and the admin.

### 1. What you need

| Thing | Notes |
|---|---|
| A Linux server or container host with HTTPS | e.g. a small VM behind Caddy or nginx, or any platform that runs a binary or a container. 1 GB RAM is plenty for testing. |
| A domain | e.g. `staging.keepsake.ng`. It must be HTTPS: release app builds refuse plain `http`. |
| Postgres 16 | Managed is easiest. You'll need its connection URL. |
| Photo storage | For staging, the server's own disk is fine (`FILESYSTEM_DISK=local`, as long as `storage/` survives deploys). For production, use an S3-compatible bucket (S3, Cloudflare R2). |
| Resend account | Sign-in codes and order emails go out by email. Verify the sending domain in Resend. |
| Paystack **test** keys | Dashboard › Settings › API Keys & Webhooks. |

> [!NOTE]
> SMS isn't connected yet (no provider chosen), so on staging **phone-number sign-in never delivers a code. Testers should sign in with email.** Apple and Google sign-in also need setup first (`mobile/env/README.md`).

### 2. Build

On your machine (or in CI), from `backend/`:

```bash
npm ci && npm run build
GOOS=linux GOARCH=amd64 go build -o app .
```

Copy these to the server, in one folder:

```
app          the binary (migrations and email templates are built in)
public/      including public/build from npm run build
storage/     writable; uploads and logs go here when FILESYSTEM_DISK=local
```

Start the binary from that folder, or set `APP_BASE_PATH` to the folder.

### 3. Environment

Set these in the host's environment or in a `.env` file next to the binary. Never commit them. A value set in the host's environment wins over `.env`.

```ini
APP_NAME=Keepsake
APP_ENV=production            # staging behaves like production: no local-only shortcuts
APP_DEBUG=false               # with debug on, a server error page shows its stack to anyone
APP_KEY=                      # a NEW key: ./app key:generate --show (never reuse your local one)
APP_URL=https://staging.keepsake.ng   # signed photo-upload URLs are built from this, so it must be exact

SERVER_HOST=0.0.0.0           # listen beyond localhost (behind your proxy)
SERVER_PORT=8000

DATABASE_URL=postgres://user:password@host:5432/keepsake?sslmode=require

SESSION_DRIVER=database
CACHE_STORE=database
QUEUE_CONNECTION=database

FILESYSTEM_DISK=local         # or s3 with the AWS_* values below
# AWS_ACCESS_KEY_ID= AWS_SECRET_ACCESS_KEY= AWS_DEFAULT_REGION= AWS_BUCKET=
# AWS_ENDPOINT=https://<account>.r2.cloudflarestorage.com  and AWS_DEFAULT_REGION=auto  (R2 only)

MAIL_MAILER=resend
RESEND_API_KEY=
MAIL_FROM_ADDRESS=hello@keepsake.ng   # on the domain verified in Resend
MAIL_FROM_NAME=Keepsake

PAYSTACK_SECRET_KEY=sk_test_…        # TEST key on staging
PAYSTACK_WEBHOOK_SECRET=             # optional; see step 6

APP_WEB_ORIGINS=                     # only if you host the Flutter web build; its exact origin, nothing else
GOOGLE_CLIENT_IDS=                   # leave empty until Google sign-in is set up
APPLE_CLIENT_IDS=

STORE_IOS_URL=                       # leave empty: the landing page badges say "almost ready"
STORE_ANDROID_URL=
```

### 4. Trust your proxy (one code change)

The server sits behind your HTTPS proxy, so it must be told to trust it. Otherwise every visitor seems to share the proxy's IP address, and the sign-in limit (30 codes an hour per network) locks everyone out together. In `backend/bootstrap/app.go`, inside `Middleware`:

```go
m.Proxies = []string{"127.0.0.1"}   // Caddy/nginx on the same VM
// or "10.0.0.0/8" for a private load balancer, or "*" for a platform with a single proxy in front
```

Rebuild after the change. Laravel Cloud needs none of this. (deployment.md "Behind a load balancer"; middleware.md "Trusting proxies")

### 5. Start it

Run each deploy in this order:

```bash
./app migrate --force          # before the new version serves requests
./app queue:restart            # makes running workers pick up the new binary
```

Keep two processes running under systemd (or your platform's process manager):

| Process | Command | Why |
|---|---|---|
| web | `./app` | serves `/`, `/api/v1`, `/admin` |
| worker | `./app queue:work` | sends every email: sign-in codes, invitations, order updates. **Without it no codes arrive.** |

There are no scheduled tasks to run yet, so the scheduler cron line is optional.

A minimal systemd unit (make a second one for the worker with `ExecStart=/srv/keepsake/app queue:work`):

```ini
# /etc/systemd/system/keepsake.service
[Unit]
Description=Keepsake
After=network.target

[Service]
WorkingDirectory=/srv/keepsake
EnvironmentFile=/srv/keepsake/.env
ExecStart=/srv/keepsake/app
Restart=always
User=keepsake

[Install]
WantedBy=multi-user.target
```

With Caddy, HTTPS is one line in `/etc/caddy/Caddyfile`: `staging.keepsake.ng { reverse_proxy 127.0.0.1:8000 }`.

Point your uptime check or load balancer health check at `https://<host>/up`, which answers 200 once the app is up.

### 6. Connect the outside services

- **First admin:** run `./app staff:add` on the server (name, email, a password of 12+ characters). Invite everyone else from Admin › Team.
- **Support numbers:** go to Admin › Settings and fill in the WhatsApp and phone numbers. Until they're set, the app's Help sheet hides them.
- **Paystack webhook:** Dashboard › Settings › API Keys & Webhooks › Test webhook URL: `https://<host>/api/v1/webhooks/paystack`. Payments are confirmed even without it (the app asks the server), but the webhook catches buyers who close the app mid-payment.
- **Photo bucket CORS** (only with `FILESYSTEM_DISK=s3` *and* the web build): allow `PUT` from the web app's origin. Native apps don't need it.

### 7. Build the app for testers

Create `mobile/env/staging.json`. It holds public values only, and it's fine to commit:

```json
{
  "API_BASE_URL": "https://staging.keepsake.ng/api/v1",
  "GOOGLE_IOS_CLIENT_ID": "",
  "GOOGLE_SERVER_CLIENT_ID": "",
  "PAYSTACK_PUBLIC_KEY": "pk_test_…"
}
```

`PAYSTACK_PUBLIC_KEY` is the public key that pairs with the server's test secret key. Then, from `mobile/`:

```bash
flutter build apk --release --dart-define-from-file=env/staging.json
```

The APK is in `build/app/outputs/flutter-apk/app-release.apk`. Send it to testers, who need to allow installs from unknown sources. It's signed with the debug key for now, so build it from the same machine each time, or testers will have to uninstall first. iOS needs a Mac and TestFlight (see `mobile/docs/NATIVE_BUILDS.md`).

Web build, optional:

```bash
flutter build web --dart-define-from-file=env/staging.json
```

Put `build/web/` on any static host, and add that origin to `APP_WEB_ORIGINS`.

### 8. Smoke test after each deploy

1. `https://<host>/up` returns 200, and `https://<host>/` shows the landing page.
2. `https://<host>/admin` lets you sign in.
3. In the app, sign in **by email**. The code arrives (if it doesn't, check the worker).
4. Pick photos, build a book and watch the uploads finish.
5. Order with a Paystack test card, e.g. `4084 0840 8408 4081`, any future date, CVV `408`, PIN `0000`, OTP `123456`. The app shows *Order placed*.
6. In Admin, the order appears with a job number. Move it to Shipping, and the buyer's email arrives.

### Before production (not staging)

- Use Paystack **live** keys and a new `APP_KEY`.
- Move photos to an S3/R2 bucket.
- Create a release keystore for Android.
- Set up Apple and Google sign-in.
- Fill in the store links.
- Check git history for keys: `git log --all -p | grep -E "sk_live_|sk_test_[A-Za-z0-9]{20,}"` should print nothing.
- See [backend/docs/SETUP.md](backend/docs/SETUP.md) › Production secrets.
