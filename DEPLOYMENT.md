# AgriLink Ghana — Production Deployment

This guide covers deploying the AgriLink Ghana MVP to a production server. The
app has two parts:

| Part     | Stack                                  | Directory   |
|----------|----------------------------------------|-------------|
| Backend  | Laravel 13 + PHP 8.3 + MySQL 8 (API)   | `backend/`  |
| Frontend | React 19 + Vite (static SPA)           | `frontend/` |

> The steps below were verified end-to-end on a Windows/Laragon host (MySQL 8.0.30,
> PHP 8.3.30, production build served and smoke-tested). The recommended topology
> below is Nginx on Linux, but the commands are the same.

---

## 1. Recommended architecture

One Nginx server, **same-origin** deployment:

- Nginx serves the built SPA (`frontend/dist`) at `https://agrilink.example.com`.
- `/api/*` is reverse-proxied (or served directly via PHP-FPM) to Laravel's
  `backend/public`.
- Because the SPA and the API share one origin, **no CORS configuration is needed**
  and cookie/session handling is simpler.
- Auth is bearer-token (Sanctum), stored client-side; the API has no sessions.

```
Browser ──► Nginx (:443)
              ├── /            → frontend/dist (index.html + assets, SPA fallback)
              └── /api/*       → Laravel (PHP-FPM, backend/public)
MySQL 8.0.30 ◄──────────────────── Laravel
```

Alternative (two origins): host the API at `api.agrilink.example.com` and the SPA
elsewhere, then set `CORS_ALLOWED_ORIGINS` on the API to the SPA origin and build
the frontend with `VITE_API_BASE_URL` pointing at the API. This is what the local
verification on this machine used.

---

## 2. Prerequisites

- PHP 8.3 CLI + FPM, Composer 2
- Node.js 20+ (LTS), npm
- MySQL 8 (or compatible)
- Nginx (or Apache)
- Access to the server to run `systemctl` / process supervisor commands

---

## 3. Database configuration

Create a dedicated database and a least-privilege app user (do **not** use `root`):

```sql
CREATE DATABASE agrilink CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'agrilink_app'@'127.0.0.1' IDENTIFIED BY '<long-random-password>';
CREATE USER 'agrilink_app'@'localhost' IDENTIFIED BY '<long-random-password>';
GRANT ALL PRIVILEGES ON agrilink.* TO 'agrilink_app'@'127.0.0.1';
GRANT ALL PRIVILEGES ON agrilink.* TO 'agrilink_app'@'localhost';
FLUSH PRIVILEGES;
```

Use a strong, randomly generated password (e.g. `openssl rand -base64 32`).

---

## 4. Backend deployment

### 4.1 Install dependencies

```bash
cd backend
composer install --no-dev --optimize-autoloader
```

### 4.2 Environment

```bash
cp .env.example .env.production
```

Configure `.env.production` (this file is gitignored — never commit secrets):

| Variable | Production value |
|---|---|
| `APP_ENV` | `production` |
| `APP_DEBUG` | `false` |
| `APP_KEY` | run `php artisan key:generate` (or set a fresh base64 key) |
| `APP_URL` | your public URL, e.g. `https://agrilink.example.com` |
| `DB_HOST` | `127.0.0.1` |
| `DB_DATABASE` | `agrilink` |
| `DB_USERNAME` | `agrilink_app` |
| `DB_PASSWORD` | your generated password |
| `CORS_ALLOWED_ORIGINS` | only needed for the two-origin setup; list SPA origin(s), comma-separated |
| `SEED_PASSWORD` | a strong password for the seeded admin account (`admin@agrilink.gh`). **Change it before going live.** |
| `SESSION_SECURE_COOKIE` | `true` when served over HTTPS |
| `LOG_LEVEL` | `info` (not `debug`) |
| `MAIL_MAILER` | set to a real mailer (SMTP) when email is enabled |

Notes:

- `SEED_PASSWORD` is read from config (`config/app.php`) so it keeps working even
  after `config:cache`.
- Keep the dev `.env` untouched; Laravel loads `.env.production` automatically when
  `APP_ENV=production`.

### 4.3 Run migrations and reference-data seed

Only reference data (admin account + 26 commodities) is seeded in production. The
demo farmers/buyers/listings/prices/enquiries are **not** included.

```bash
APP_ENV=production php artisan migrate --force
APP_ENV=production php artisan db:seed --class=AdminSeeder --force
APP_ENV=production php artisan db:seed --class=CommoditySeeder --force
```

Both seeders are idempotent (`updateOrCreate`) and safe to re-run.

### 4.4 Optimize and link storage

```bash
APP_ENV=production php artisan storage:link
APP_ENV=production php artisan optimize   # config, routes, views, events caches
```

- Ensure `storage/` and `bootstrap/cache/` are writable by the web user
  (`chmod -R ug+rwX storage bootstrap/cache`).
- Routes must not use closures — this project already routes `/api/health`
  (`HealthController`) and `/` (`WelcomeController`) through controllers so
  `route:cache` works.

### 4.5 Serving (Nginx + PHP-FPM)

`backend/public` is the web root for Laravel. Example Nginx server block for the
single-origin topology:

```nginx
server {
    listen 80;
    server_name agrilink.example.com;
    root /var/www/agrilink/frontend/dist;

    index index.html;

    location /api/ {
        proxy_pass http://127.0.0.1:9000;   # or: fastcgi_pass unix:/run/php/php8.3-fpm.sock with SCRIPT_FILENAME
    }

    # SPA fallback
    location / {
        try_files $uri /index.html;
    }

    location ~* \.(js|css|png|jpg|jpeg|gif|svg|ico|woff2?)$ {
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
```

The cleanest FPM setup routes the SPA at the web root and the API with a PHP-FPM
config:

```nginx
location /api/ {
    root /var/www/agrilink/backend/public;
    try_files $uri /index.php$is_args$args;
}

location ~ ^/index\.php(/|$) {
    fastcgi_pass unix:/run/php/php8.3-fpm.sock;
    fastcgi_param SCRIPT_FILENAME /var/www/agrilink/backend/public$fastcgi_script_name;
    include fastcgi_params;
}
```

Enable HTTPS (certbot / Let's Encrypt) and redirect HTTP→HTTPS.

---

## 5. Frontend build

```bash
cd frontend
npm ci
```

Create `frontend/.env.production`:

```
# Same-origin (Nginx proxy) setup:
VITE_API_BASE_URL=/api

# OR two-origin setup:
VITE_API_BASE_URL=https://api.agrilink.example.com/api
```

Then build:

```bash
npm run build
```

The built static files land in `frontend/dist/`. Deploy that directory (rsync/scp)
to the Nginx web root. Vite inlines the API base URL at build time, so rebuild
whenever the API URL changes.

> `frontend/.env`, `.env.*` and `backend/.env*` are gitignored; only the
> `.env.example` templates are committed.

---

## 6. Verification / smoke test

After starting the stack, run these checks (replace the host):

```bash
# Health
curl -s https://agrilink.example.com/api/health
# → {"status":"ok","application":"AgriLink Ghana","timestamp":"..."}

# Unauthenticated access must be a JSON 401 (not 500, not a redirect)
curl -s -o /dev/null -w "%{http_code}" https://agrilink.example.com/api/auth/me   # 401

# Public routes
curl -s -o /dev/null -w "%{http_code}" https://agrilink.example.com/api/commodities         # 200
curl -s -o /dev/null -w "%{http_code}" https://agrilink.example.com/api/marketplace/listings # 200
curl -s -o /dev/null -w "%{http_code}" https://agrilink.example.com/api/market-prices        # 200

# Frontend
curl -s -o /dev/null -w "%{http_code}" https://agrilink.example.com/         # 200 (index.html)
curl -s -o /dev/null -w "%{http_code}" https://agrilink.example.com/login    # 200 (SPA fallback)
```

Full end-to-end flow (register → login → create listing → buyer enquiry →
admin dashboard → logout) was verified against a production-mode backend with a
real MySQL database. Repeat it after every deploy:

1. Register a farmer → 201
2. Login farmer → token
3. Create a listing (commodity must exist) → 201
4. Login admin (`admin@agrilink.gh` + your `SEED_PASSWORD`) → token, role `admin`
5. GET `/api/admin/dashboard` → 200
6. Register a buyer → 201
7. GET `/api/marketplace/listings` → contains the listing
8. POST `/api/listings/{id}/enquiries` as buyer → 201
9. Logout → token is invalidated (subsequent `/api/auth/me` → 401)

---

## 7. Backups

```bash
# Dump the whole DB (recommended frequency: nightly)
mysqldump --single-transaction --routines agrilink > agrilink-$(date +%F).sql

# Restore
mysql agrilink < agrilink-YYYY-MM-DD.sql
```

Store backups off-server. Also back up `backend/storage/app` (uploaded files).

---

## 8. Deploying an update

```bash
cd backend
git pull
composer install --no-dev --optimize-autoloader
APP_ENV=production php artisan migrate --force
APP_ENV=production php artisan optimize
sudo systemctl reload php8.3-fpm nginx

cd ../frontend
npm ci && npm run build    # then rsync dist/ to the web root
```

If a deploy goes wrong, `php artisan down` (maintenance mode) shows a friendly page,
then `php artisan up` when done.

---

## 9. Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `Route [login] not defined` / 500 on unauthenticated request | Outdated code. This is fixed in `bootstrap/app.php` via `redirectGuestsTo(...)` returning a JSON 401. Redeploy. |
| Admin login fails after `config:cache` | Seeders read `config('app.seed_password')`, not `env()`. Re-run `db:seed --class=AdminSeeder` with `APP_ENV=production`. |
| 419 / cookie issues over HTTPS | Set `SESSION_SECURE_COOKIE=true`. |
| API unreachable from SPA, CORS errors | Same-origin proxy missing, or `CORS_ALLOWED_ORIGINS` does not include the SPA origin. Verify `location /api` in Nginx / the CORS env. |
| `storage/` not writable | `chmod -R ug+rwX storage bootstrap/cache`, restart FPM. |
| White page, assets 404 | `frontend/dist` not deployed / web root points at `frontend` not `frontend/dist`. |
| `env()` returns null after caching | `env()` is only reliable inside `config/*` files. Never call it from seeders/controllers. |
| `php artisan route:cache` fails | A route uses a Closure. Routes must use controllers (see 4.4). |
| App runs but looks like dev | `APP_ENV`/`APP_DEBUG` cached wrong. Clear with `php artisan optimize:clear`, fix `.env.production`, re-optimize. |
| Queues/notifications not sending | `QUEUE_CONNECTION=database` — run `php artisan queue:work`. |

---

## 10. Files that matter

- `backend/.env.production` — production environment (gitignored, secrets live here)
- `backend/.env.example` — documented template (committed)
- `backend/config/cors.php` — CORS origins from `CORS_ALLOWED_ORIGINS`
- `backend/bootstrap/app.php` — middleware + JSON 401 guest handling
- `backend/database/seeders/AdminSeeder.php`, `CommoditySeeder.php` — production seeders
- `frontend/.env.production` — `VITE_API_BASE_URL` for the build (gitignored)
- `frontend/dist/` — built SPA to serve
