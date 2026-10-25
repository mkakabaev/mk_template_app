# Local API for the MK Template App

MVP FastAPI server: sign-in, sign-up, current user, posts, comments, and a credentials hint for the Flutter sign-in screen. Default store is SQLite; SQLAlchemy stays dialect-agnostic so Postgres is an env/driver swap later.

## Run (local)

From `backend/`:

```bash
./run.zsh
```

The script runs `uv sync --extra dev` (lockfile + `.venv`, Python from `.python-version`) then starts Uvicorn on `127.0.0.1:8000` with reload. Extra args are passed through, e.g. `./run.zsh --port 8001`. Requires [uv](https://docs.astral.sh/uv/).

Copy `.env.example` to `.env` if you want to override defaults. `JWT_SECRET` should be changed before any public deploy. Set `LOG_RESPONSE_BODY=true` to print response payloads to the console while debugging.

Flutter `dev` / `stage` flavors use `http://127.0.0.1:8000` (iOS Simulator and desktop). Android emulator: `http://10.0.2.2:8000`. A physical device needs this machine's LAN IP.

## Seeded login

On first start, the empty database is filled with up to 10 users, each with generated posts and comments. `GET /auth/credentials-hint` (public) returns a random **seeded** user's username and password. Self-registered users are never included. Turn it off with `CREDENTIALS_HINT_ENABLED=false` before running a public instance.

## Switch to Postgres later

1. Run Postgres.
2. `DATABASE_URL=postgresql+psycopg://user:pass@host:5432/dbname`
3. `pip install -e ".[postgres]"`
4. Start the API. This MVP uses `create_all` on startup (no Alembic yet). Existing SQLite data is not migrated automatically.

## Docker (later)

Not included in this MVP. The intended shape: `uvicorn mk_backend.main:app --host 0.0.0.0 --port 8000`, volume for `data/` if still on SQLite, env for `DATABASE_URL`, `JWT_SECRET`, `CORS_ORIGINS`, token TTLs, and `CREDENTIALS_HINT_ENABLED`.
