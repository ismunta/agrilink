# AgriLink Ghana

A digital marketplace that connects Ghanaian farmers directly with buyers,
replacing informal, fragmented price discovery with a structured platform for
listing produce, browsing the market, and exchanging enquiries.

| Part | Stack | Directory |
| --- | --- | --- |
| Backend | Laravel 13 · PHP 8.3 · MySQL 8 (REST API) | `backend/` |
| Frontend | React 19 · Vite 8 · TypeScript (SPA) | `frontend/` |

---

## Table of contents

1. [Project overview](#project-overview)
2. [Problem statement](#problem-statement)
3. [Objectives](#objectives)
4. [Target users](#target-users)
5. [Features](#features)
6. [Technology stack](#technology-stack)
7. [Installation](#installation)
8. [Configuration](#configuration)
9. [Running locally](#running-locally)
10. [Testing](#testing)
11. [Deployment](#deployment)

---

## Project overview

AgriLink Ghana is a two-part web application:

- a **REST API** (Laravel) that manages users, farmers, buyers, produce listings,
  market prices, and enquiries; and
- a **single-page application** (React) that farmers, buyers, and administrators
  use to interact with the marketplace.

Farmers publish produce listings (quantity, unit, price, region, district).
Buyers browse and filter the public marketplace, view market-price history, and
send enquiries to farmers. Administrators moderate users, commodities, listings,
and market prices through a dashboard. Registration is open to farmers and
buyers; administration is reserved for seeded admin accounts.

## Problem statement

Smallholder farmers in Ghana often sell through informal channels with limited
access to market information. Buyers struggle to find reliable, consistent
suppliers, and both sides rely on word of mouth or intermediaries, resulting in:

- **Poor price transparency** — farmers rarely know prevailing wholesale/retail
  prices across markets;
- **Fragmented discovery** — no central place to find produce, quantities, and
  locations; and
- **High transaction friction** — contacting a seller is ad hoc and unrecorded.

AgriLink Ghana addresses this by providing a structured marketplace with
searchable listings, reference market prices, and a built-in enquiry channel.

## Objectives

- **O1 — Listing platform:** let farmers publish and manage produce listings
  quickly and correctly (quantity, unit, price, location, availability).
- **O2 — Marketplace discovery:** let buyers search and filter listings by
  commodity, region, and price without an account.
- **O3 — Price reference:** publish wholesale/retail price reference data per
  market and commodity, with a per-commodity history view.
- **O4 — Direct enquiries:** enable buyers to contact farmers for a listing and
  farmers to manage and respond to those enquiries.
- **O5 — Governance:** give administrators moderation over users, commodities,
  listings, and market prices, including the ability to deactivate accounts.
- **O6 — Quality:** deliver a tested, documented, deployable MVP with a clean
  API contract and role-based authorisation.

## Target users

| User | Description | Primary needs |
| --- | --- | --- |
| **Farmer** | Individual or smallholder farmer in Ghana | Publish/manage listings, respond to buyer enquiries, track engagement |
| **Buyer** | Trader, aggregator, processor, or business | Search listings, compare prices, contact farmers |
| **Administrator** | Platform operator | Moderate content, manage users/commodities/prices, view platform stats |

Anonymous visitors can browse the marketplace and market prices without an
account.

## Features

**Public / discovery**

- Landing page with platform overview and API health status
- Public marketplace with search, commodity/region/price filters and pagination
- Public listing detail page with farmer information
- Public market-price reference (wholesale/retail) with filters and a per-commodity
  price-history chart
- Public commodity reference list

**Authentication & accounts**

- Farmer and buyer registration with validation (role picker, unique email,
  password confirmation)
- Login/logout, current-user endpoint
- Token-based sessions (Laravel Sanctum bearer tokens)

**Farmer**

- Profile management (phone, region, district, farm name, size)
- Produce listing CRUD (create, edit, view, delete) plus status transitions
  (`available` / `sold` / `deleted`)
- Incoming enquiries inbox with status management (`pending` / `responded` / `closed`)

**Buyer**

- Send enquiries to a listing (message + contact preference)
- Enquiries sent inbox and detail views

**Admin**

- Dashboard with platform statistics and charts
- User management (search, filter, activate/deactivate — tokens revoked on
  deactivation, last active admin protected)
- Listing moderation (soft-remove)
- Commodity CRUD and activation control
- Market-price CRUD (create, update, delete, pagination)

**Platform**

- Consistent JSON API envelope (`success`, `message`, `data`, `pagination`,
  `errors`)
- Rate limiting on register/login; JSON 401 for unauthenticated API access
- Production build optimisations (`config/route/view/event` caching)
- Health-check endpoint

## Technology stack

| Layer | Technology |
| --- | --- |
| Language (backend) | PHP 8.3 |
| Framework (backend) | Laravel 13 (13.25.0) |
| Auth (backend) | Laravel Sanctum 4 (personal access tokens) |
| Database | MySQL 8 (dev & production), SQLite `:memory:` (tests) |
| ORM | Eloquent |
| Language (frontend) | TypeScript (strict) |
| Frontend framework | React 19 (SPA) |
| Build tool | Vite 8 |
| Routing (frontend) | React Router 7 |
| Styling | Tailwind CSS 4 + shadcn/ui components (Radix primitives) |
| HTTP client | Axios |
| Charts | Hand-rolled pure-SVG components (no chart library) |
| Backend tests | PHPUnit 12 (`php artisan test`) |
| Frontend tests | Vitest 4 + Testing Library + jsdom |
| Lint | oxlint (frontend) |
| Code style | Laravel Pint (configured) |
| Runtime (dev) | Laragon (Apache/Nginx, MySQL 8.0.30, PHP 8.3.30) |

## Installation

### Prerequisites

- PHP 8.3 (CLI + extensions: `pdo_mysql`, `sqlite3`, `mbstring`, `openssl`)
- Composer 2
- Node.js 20+ and npm
- MySQL 8 (or SQLite for a minimal setup)

### 1. Clone the repository

```bash
git clone <repository-url> agrilink
cd agrilink
```

### 2. Backend

```bash
cd backend
composer install

# Create the environment file and a fresh app key
cp .env.example .env
php artisan key:generate
```

Create a database (e.g. `agrilink`) and update `DB_*` values in `.env`.

```bash
php artisan migrate --seed
```

`--seed` loads reference data (admin account + 26 commodities) and, for
non-production environments, demo farmers, buyers, listings, prices, and
enquiries.

### 3. Frontend

```bash
cd ../frontend
npm install
```

## Configuration

### Backend `.env` (see `.env.example`)

| Variable | Purpose |
| --- | --- |
| `APP_ENV` | `local` / `production` / `testing` |
| `APP_KEY` | App encryption key (`php artisan key:generate`) |
| `APP_DEBUG` | Show detailed errors in development; **must be `false` in production** |
| `APP_URL` | Public URL of the app |
| `DB_*` | Database connection (host, port, name, user, password) |
| `CORS_ALLOWED_ORIGINS` | Comma-separated origins allowed to call the API |
| `SEED_PASSWORD` | Password for seeded accounts (used via `config('app.seed_password')`, so it survives `config:cache`) |
| `SESSION_SECURE_COOKIE` | `true` when served over HTTPS |
| `LOG_LEVEL` | `debug` (dev) / `info` (prod) |

Environment-specific overrides (e.g. `.env.production`) are loaded automatically
when `APP_ENV` is set accordingly. `.env*` files are gitignored; only
`.env.example` is committed.

### Frontend `.env.production`

```env
VITE_API_BASE_URL=/api            # same-origin (Nginx proxy) — recommended
# or
VITE_API_BASE_URL=http://localhost:8000/api   # direct API origin (dev / CORS)
```

`VITE_API_BASE_URL` is inlined into the bundle at build time.

## Running locally

Terminal 1 — backend:

```bash
cd backend
php artisan serve
```

The API is available at `http://localhost:8000/api` (health check:
`GET /api/health`).

Terminal 2 — frontend:

```bash
cd frontend
npm run dev
```

The SPA is available at `http://localhost:5173`. In development, set
`VITE_API_BASE_URL=http://localhost:8000/api` and add `http://localhost:5173` to
`CORS_ALLOWED_ORIGINS`.

Seed accounts (dev, using `SEED_PASSWORD`):

- Admin: `admin@agrilink.gh`
- Demo farmers: `kwame@example.com`, `ama@example.com`, `kojo@example.com`,
  `abena@example.com`, `kofi@example.com`
- Demo buyers: `emmanuel@example.com`, `grace@example.com`, `samuel@example.com`,
  `rebecca@example.com`, `daniel@example.com`

## Testing

```bash
# Backend — full suite (183 tests / 682 assertions)
cd backend
php artisan test

# Frontend — tests, lint, and production build sanity
cd frontend
npm run test
npm run lint
npm run build
```

See [TESTING.md](./TESTING.md) for the full strategy, coverage, results, and
known defects.

## Deployment

Production deployment (database provisioning, environment setup, migrations,
seed of reference data only, optimisation, Nginx configuration, backups, and a
smoke-test checklist) is documented in [DEPLOYMENT.md](./DEPLOYMENT.md).

High-level summary:

```bash
# Backend
composer install --no-dev --optimize-autoloader
APP_ENV=production php artisan migrate --force
APP_ENV=production php artisan db:seed --class=AdminSeeder --force
APP_ENV=production php artisan db:seed --class=CommoditySeeder --force
APP_ENV=production php artisan storage:link
APP_ENV=production php artisan optimize

# Frontend
npm ci
npm run build     # then serve frontend/dist behind a web server with an /api proxy
```

The deployment was verified end-to-end on a production-mode stack (real MySQL
database, `APP_DEBUG=false`, cached configuration, production build) with the
full register → login → listing → enquiry → admin → logout flow passing.

---

## Documentation index

| Document | Purpose |
| --- | --- |
| [README.md](./README.md) | Overview, setup, usage |
| [REQUIREMENTS.md](./REQUIREMENTS.md) | Stakeholders, functional/non-functional requirements, business rules, MoSCoW, traceability |
| [ARCHITECTURE.md](./ARCHITECTURE.md) | System, frontend, backend, and database architecture; auth, authorisation, security |
| [TESTING.md](./TESTING.md) | Test strategy, unit/integration/system/acceptance/security testing, results, known defects |
| [DEPLOYMENT.md](./DEPLOYMENT.md) | Production deployment runbook and troubleshooting |
| [TECHNICAL_DEBT.md](./TECHNICAL_DEBT.md) | Technical-debt register and repayment history |
| [FUTURE_EVOLUTION.md](./FUTURE_EVOLUTION.md) | Versioned product roadmap (1.1 → 5.0) |
| [EXAMINATION_EVIDENCE.md](./EXAMINATION_EVIDENCE.md) | Mapping of the project to the software-engineering lifecycle requirements |
