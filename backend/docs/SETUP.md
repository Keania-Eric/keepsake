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

## Data
The database lives in the Podman volume `keepsake-pg-data`. `podman rm -f keepsake-pg` keeps the volume; `podman volume rm keepsake-pg-data` deletes all data.
