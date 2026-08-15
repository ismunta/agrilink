# AgriLink Ghana — Software Architecture

This document describes the architecture of the AgriLink Ghana MVP as implemented
in the `backend/` (Laravel) and `frontend/` (React) directories.

---

## 1. System architecture

AgriLink Ghana is a **client–server** web application with a **JSON REST API**
backend and a **single-page application** (SPA) frontend.

```
┌────────────────────────────┐         HTTPS / JSON          ┌──────────────────────────────┐
│   Browser (React SPA)      │  ────►  GET/POST/PUT/PATCH    │   Laravel 13 REST API        │
│   frontend/dist            │  ◄────  JSON envelopes        │   backend/public (PHP-FPM)   │
│   · react-router (SPA)     │                               │   · Controllers / Middleware │
│   · Axios (bearer token)   │                               │   · Eloquent models          │
│   · Tailwind/Radix UI      │                               │   · Sanctum (tokens)         │
└────────────────────────────┘                               └──────────────┬───────────────┘
                                                               ┌────────────▼───────────────┐
                                                               │   MySQL 8                   │
                                                               │   users, profiles, listings,│
                                                               │   commodities, prices,      │
                                                               │   enquiries, tokens, ...    │
                                                               └────────────────────────────┘
```

**Key properties**

- The frontend and API are deployed separately; in the recommended production
  topology an Nginx server serves the SPA and reverse-proxies `/api/*` to
  Laravel (same origin — no CORS needed). The two-origin topology (distinct
  SPA/API hosts + CORS) was also verified.
- The API is **stateless**: clients authenticate with a bearer token on every
  request; the server keeps no session for API clients.
- All API responses use a shared envelope: `{ success, message?, data?, pagination?, errors? }`.

## 2. Component responsibilities

### Backend (Laravel)

| Component | Responsibility |
| --- | --- |
| `routes/api.php` | Declares all API routes; groups them by role middleware (`role:farmer`, `role:buyer`, `role:admin`) under `auth:sanctum` + `user.active`; applies `throttle:10,1` to register/login |
| `routes/web.php` | Serves the Blade welcome page at `/` (web route only) |
| `App\Http\Controllers\Api\*` | Request handling, validation, authorisation checks, response formatting. Per-module: `AuthController`, `FarmerController`, `MarketplaceController`, `CommodityController`, `MarketPriceController`, `EnquiryController`, `AdminController`, `HealthController` |
| `App\Http\Middleware\RoleMiddleware` | Guards routes to a single role; returns 403 JSON otherwise |
| `App\Http\Middleware\EnsureUserIsActive` | Rejects requests from deactivated users (403) even with a valid token |
| `App\Models\*` | Eloquent models (7): `User`, `FarmerProfile`, `BuyerProfile`, `ProduceListing`, `Commodity`, `MarketPrice`, `Enquiry` — relationships, casts, scopes, and the listing positivity guard |
| `bootstrap/app.php` | Application wiring: middleware aliases, JSON 401 guest handling (`redirectGuestsTo`), and the global `ValidationException` → 422 envelope renderer |
| `database/migrations/` | Schema (15 migrations, versioned and forward-only for production) |
| `database/seeders/` | Reference data (`AdminSeeder`, `CommoditySeeder`) and dev demo data (`FarmerSeeder`, `BuyerSeeder`, `ListingSeeder`, `MarketPriceSeeder`, `EnquirySeeder`) |
| `database/factories/` | 7 factories used by tests |

### Frontend (React SPA)

| Component | Responsibility |
| --- | --- |
| `src/main.jsx` | Bundle entry; mounts `<App/>` |
| `src/App.jsx` | Router: 20 routes across public, farmer, buyer, and admin areas; inline `Home` landing page; renders `<AuthProvider>`, `<MainLayout>`, `<Toaster>` |
| `src/contexts/AuthContext.tsx` | Authentication state (user/token/loading/error), `register`/`login`/`logout`/`me()`, localStorage persistence with corruption-safe parsing |
| `src/lib/api.ts` | Axios instance: base URL from `VITE_API_BASE_URL`, bearer-token request interceptor, 401 response interceptor (clears storage, redirects to `/login`) |
| `src/services/*` | Typed API clients (`authService`, `farmerService`, `marketplaceService`, `marketPriceService`, `enquiryService`, `adminService`, `commodityService`, `healthService`) |
| `src/pages/*` | Screen components (18): auth, public discovery, farmer, buyer, and admin modules |
| `src/components/*` | Shared UI: `ProtectedRoute` (route guard), `Header`, `Footer`, `LoadingState`, `ErrorState`, `EmptyState`, `EnquiryForm`, pure-SVG `BarChart`/`PriceHistoryChart` |
| `src/components/ui/*` | shadcn-style primitives (button, badge, card, alert, dialog, input, select, textarea, skeleton, label) |
| `src/layouts/MainLayout.tsx` | Header + main + footer shell |

## 3. Frontend architecture

- **Routing:** React Router 7 (`BrowserRouter`). Route protection uses the
  `ProtectedRoute` wrapper with an `allowedRoles` prop:

  | Area | Routes | Guard |
  | --- | --- | --- |
  | Public | `/`, `/login`, `/register`, `/marketplace`, `/marketplace/listings/:id`, `/market-prices` | none |
  | Shared | `/dashboard` | any authenticated role |
  | Farmer | `/farmer/profile`, `/farmer/listings`, `/farmer/listings/create`, `/farmer/listings/:id/edit`, `/farmer/enquiries`, `/farmer/enquiries/:id` | `role: farmer` |
  | Buyer | `/buyer/enquiries`, `/buyer/enquiries/:id` | `role: buyer` |
  | Admin | `/admin`, `/admin/users`, `/admin/listings`, `/admin/commodities`, `/admin/market-prices` | `role: admin` |

- **Data flow:** pages call typed services, which call the shared Axios instance.
  Responses are `{success, data, pagination}`; pages manage `loading`/`error`/
  `data` state locally and render shared `LoadingState`/`ErrorState`/`EmptyState`
  components. There is no global state library; `AuthContext` (React context) is
  the only shared store.
- **Validation:** forms use hand-rolled `validateForm()` helpers (no form
  library); server-side validation remains the source of truth and 422 `errors`
  are surfaced to the user.
- **Charts:** `BarChart` and `PriceHistoryChart` are pure-SVG components (no
  chart dependency).
- **Styling:** Tailwind CSS 4 with shadcn/ui design tokens; Radix primitives for
  accessible overlays and selects.
- **Known structural notes:** the two entry files (`App.jsx`, `main.jsx`) are
  the only `.jsx` files and bypass strict TypeScript; all other source is strict
  `.tsx`/`.ts`. There is no route-level code splitting (tracked as debt TD-37
  and the 500 kB chunk warning).

## 4. Backend architecture

- **Request pipeline:** request → `public/index.php` → kernel middleware
  (CORS, validation, trusted proxies) → route middleware (`auth:sanctum`,
  `user.active`, `role:...`) → controller → JSON response. Unauthenticated API
  requests get a JSON 401 from `redirectGuestsTo`; validation failures are
  normalised to the shared 422 envelope by the global exception handler.
- **Controllers** are the single application layer: each validates with
  `Validator::make`, performs ownership/role checks, uses Eloquent for data, and
  returns the shared envelope. No service/repository layer exists in the MVP
  (refactor debt TD-34/TD-35).
- **Models** expose relationships, casts (`decimal`, `date`, `boolean`,
  `hashed`), query scopes, and a defensive `ProduceListing::saving` guard that
  rejects non-positive quantity/price.
- **Database access** is exclusively through Eloquent; the connection is MySQL
  in dev/production and in-memory SQLite (`RefreshDatabase`) in tests.
- **Configures** driven by environment: CORS origins, Sanctum token behaviour,
  seed password (in `config/app.php` so it survives `config:cache`), session
  driver.

## 5. Database architecture

**users** — `id`, `name`, `email` (unique), `role` enum(`farmer`,`buyer`,`admin`)
default `farmer`, `is_active` bool default `true` (indexed), `password`,
`email_verified_at` (nullable), `remember_token`, timestamps.

**farmer_profiles** — `id`, `user_id` (unique FK→users, cascade), `phone`,
`region` (NOT NULL, indexed), `district`, `farm_name`, `farm_size`
decimal(10,2), `farm_size_unit`.

**buyer_profiles** — `id`, `user_id` (unique FK→users, cascade), `phone`,
`company_name`, `region` (indexed), `address`.

**commodities** — `id`, `name` (unique), `description`, `is_active`
(indexed).

**produce_listings** — `id`, `farmer_id` (FK→farmer_profiles, cascade),
`commodity_id` (FK→commodities, restrict), `title`, `description`, `quantity`
decimal, `unit`, `price_per_unit` decimal, `region`, `district`, `status`
enum(`available`,`sold`,`deleted`) default `available`, `available_until`
(date, nullable). Indexes on `farmer_id`, `commodity_id`, `status`, `region`,
`created_at`, `(status, commodity_id)`.

**market_prices** — `id`, `commodity_id` (FK, cascade), `market` (indexed),
`region` (indexed), `price` decimal, `price_type` enum(`wholesale`,`retail`)
(indexed), `price_unit` default `kg`, `price_date` (indexed), `source`,
`(commodity_id, price_date)` index. One row per price type (restructured by
migration `2026_08_13_150000`).

**enquiries** — `id`, `listing_id` (FK cascade), `buyer_id` (FK cascade),
`farmer_id` (FK cascade), `message`, `contact_preference`
enum(`phone`,`email`,`both`), `status` enum(`pending`,`responded`,`closed`),
indexes on `listing_id`, `buyer_id`, `farmer_id`, `status`, `(farmer_id, status)`.

**Platform tables** — `personal_access_tokens` (Sanctum), `sessions`, `cache`/
`cache_locks`, `jobs`/`job_batches`/`failed_jobs`, `password_reset_tokens`,
`migrations`.

Referential integrity is enforced with foreign keys; `commodity_id` on listings
uses `restrict` (a commodity with listings cannot be hard-deleted), and the
1:1 user→profile relationship is enforced with unique indexes.

## 6. Authentication

- **Mechanism:** Laravel Sanctum **personal access tokens**. On register/login
  the server mints a token (`createToken('auth-token')`) returned as
  `data.token`. The client sends `Authorization: Bearer <token>` on every request
  (Axios request interceptor).
- **Token lifecycle:** tokens are revoked on logout (`AuthController::logout`
  deletes the current token) and when an admin deactivates a user (all tokens
  revoked). Tokens have **no expiry** in the MVP (debt TD-01).
- **Storage:** the token and a cached user object live in `localStorage`
  (`auth_token`, `auth_user`). The client parses `auth_user` defensively and
  clears stale sessions on 401 (debt TD-27 for the XSS trade-off).
- **401 handling:** any 401 clears storage and redirects to `/login` via the
  Axios response interceptor.

## 7. Authorisation

Authorisation is enforced **server-side** on every protected route (never
trusted to the client):

1. `auth:sanctum` — requires a valid bearer token; otherwise JSON 401
   (`redirectGuestsTo` in `bootstrap/app.php`).
2. `user.active` (`EnsureUserIsActive`) — rejects tokens belonging to
   deactivated users with 403.
3. `role:farmer|buyer|admin` (`RoleMiddleware`) — restricts route groups to the
   matching role; 403 otherwise.
4. **Ownership checks** inside controllers — a farmer can only operate on their
   own listings/enquiries; a buyer only on their own enquiries (404 for foreign
   resources, 403 for unauthorised actions).

The client mirrors this with `ProtectedRoute` role gating for UX, but the server
remains authoritative.

## 8. Security decisions

| Decision | Implementation | Rationale |
| --- | --- | --- |
| Bearer tokens over cookies (MVP) | Sanctum personal access tokens | Simplest SPA integration; cookies deferred (TD-03) with the token-storage risk documented (TD-27) |
| Brute-force protection | `throttle:10,1` on register/login | Limits credential stuffing on auth endpoints; broader rate limiting tracked (TD-04) |
| Consistent 401/403/422 JSON | `redirectGuestsTo` + global `ValidationException` renderer + role/active middleware | No leaking of HTML error pages or stack traces; single client contract |
| Debug off in production | `.env.production` (`APP_DEBUG=false`); verified no stack traces in smoke tests | Prevents information disclosure |
| Secrets never committed | `.gitignore` in both repos excludes `.env*`, cache files | Verified: backend `.env.production` ignored; frontend now ignores `.env`/`.env.production` |
| Input validation on all write paths | `Validator::make` rules per controller (lengths, enums, `exists:commodities,id`, active-commodity rule) | Prevents invalid/abusive data; consistent 422 envelope |
| Password hashing | bcrypt rounds 12 | Standard Laravel hashing |
| CORS allow-list | `config/cors.php` reads `CORS_ALLOWED_ORIGINS` | Only known SPA origins can call the API; default dev origins |
| Deactivation kills access | `EnsureUserIsActive` + token revocation on deactivate | Deactivated users lose access immediately and permanently |
| Guarded admin operations | last-admin and self-deactivation protections in `AdminController` | Prevents locking the platform out |
| Model-level data guard | `ProduceListing::saving` rejects non-positive quantity/price | Defence in depth below controller validation |

**Accepted residual risks** (tracked in TECHNICAL_DEBT.md): token expiry
(TD-01), rate limiting beyond auth routes (TD-04), mass-assignment surface from
`role`/`is_active` fillable (TD-05), `localStorage` token exposure (TD-27),
and unverified email accounts (TD-09).
