# AgriLink Ghana — Testing & QA

This document records the test strategy and evidence for the AgriLink Ghana
platform (Laravel backend + React frontend). Testing was performed in dedicated
phases: an initial QA phase (tests + defect fixes), a codebase audit phase
(technical-debt review with regression verification), and a production
deployment phase (end-to-end smoke tests against a production-mode stack).

## 1. Test strategy

| Layer | Tooling | Scope |
| --- | --- | --- |
| Unit testing | PHPUnit 12 (backend) · Vitest 4 (frontend) | Models, validation rules, scopes/casts, pure helpers, client-side form validation |
| Integration (feature) testing | Laravel `php artisan test` (HTTP-level) | API endpoints, DB, auth/authorisation, ownership, pagination, response contracts |
| System testing | Backend + frontend suites together + production build | Whole-system behaviour, build integrity, lint |
| Acceptance testing | Documented manual scenario (Section 6) + production smoke test | End-to-end flows across all three roles |
| Security testing | Dedicated `SecurityTest` feature suite | Token handling, role escalation, throttling, deactivation, CSRF posture |

**Environment notes**

- Backend tests run against in-memory SQLite with `RefreshDatabase`
  (`phpunit.xml`): `SESSION_DRIVER=array`, `CACHE_STORE=array`,
  `QUEUE_CONNECTION=sync`, `BCRYPT_ROUNDS=4`.
- Frontend tests run in `jsdom`. The Vitest `forks` pool hangs on Windows, so
  the config uses `pool: 'threads'`.
- API authentication is bearer-token (Sanctum) — no sessions, so CSRF applies
  only to the web welcome route.

**Commands**

```bash
# Backend — full suite
cd backend
php artisan test              # 183 tests / 682 assertions

# Frontend — tests, lint, build sanity
cd frontend
npm run test
npm run test:watch
npm run lint                  # oxlint, 0 errors
npm run build                 # production build
```

## 2. Unit testing

**Backend** (`tests/Unit`, plus model-focused feature files):

- `ModelValidationTest` — validation rules on models.
- `ModelRelationshipTest` — relationships, casts, and scopes resolve correctly.
- `CommodityTest` — commodity model behaviour (active scope, uniqueness).
- The `ProduceListing::saving` guard (rejects non-positive quantity/price) is
  exercised via the model tests.

**Frontend:**

- `Login.test.tsx` — client-side validation rules (required email/password,
  email format, password length) as unit-level assertions on the form logic.

## 3. Integration testing (feature tests)

Feature suites in `backend/tests/Feature` (HTTP-level against the full app
stack, including the database):

| File | Focus |
| --- | --- |
| `AuthenticationTest` | Register/login/logout/me, validation, token issuance |
| `SecurityTest` | Token bypass (missing/garbage/malformed/empty), token revocation on logout, cross-user tokens, role escalation, cross-role access (403), ownership violations, deactivated-account rejection, deactivation revokes all tokens, login throttling, CSRF posture |
| `APIContractTest` | Response envelopes (`success` key), HTTP status codes (201/200/401/403/404/422/429), marketplace & admin pagination contracts, `per_page` caps, page-beyond-last, error consistency |
| `RoleRestrictionTest` | Role → route matrix denials |
| `AdminModuleTest` | Dashboard, users, listings, commodities, market prices admin CRUD, guard against removing last admin |
| `FarmerModuleTest` | Profile, listings CRUD + status updates, ownership isolation |
| `BuyerModuleTest` | View own enquiries, status filtering, pagination, cannot create listings (403), cannot view farmer profile (403) |
| `EnquiryTest` | Buyer→farmer enquiries, farmer responses, status transitions |
| `MarketplaceTest` | Public listing browse/search/filter/detail |
| `MarketPriceTest` | Public index (search, commodity/type/date/price filters, date range), admin CRUD, validation, authorisation |
| `ListingCommodityGuardTest` | Listings can only reference active commodities (create + update) |

## 4. System testing

- **Backend suite as a whole** exercises the complete request pipeline
  (middleware → controller → Eloquent → response) against a real in-memory DB.
- **Frontend suite** exercises real component behaviour (rendering, user
  events, routing guards) against mocked API layers.
- **Build integrity:** `npm run build` succeeds for the production bundle
  (603 kB JS / 40.9 kB CSS, gzip 172.7 kB / 8.0 kB).
- **Static analysis:** `npm run lint` (oxlint) reports 0 errors (3 pre-existing
  fast-refresh `only-export-components` warnings in `AuthContext.tsx`,
  `button.tsx`, `badge.tsx` — intentional component+helper exports).

## 5. Acceptance testing

The MVP was accepted against the following documented end-to-end scenario
(manual acceptance) and the production smoke test (below).

**Manual acceptance scenario** (dev stack: backend `:8000`, frontend `:5173`,
seeded DB):

1. **Health** — `GET /api/health` returns `status: ok`.
2. **Register a farmer** — valid data succeeds (201); duplicate email, short
   password, invalid role all rejected client-side and server-side.
3. **Register a buyer** — same checks for the buyer role.
4. **Farmer login** — valid credentials succeed and land on the dashboard;
   wrong password shows the API error message; 11 rapid failed attempts are
   throttled (429).
5. **Farmer creates a listing** — publish a listing for an active commodity;
   edit it; mark it sold. A listing cannot be created/edited to an inactive
   commodity.
6. **Buyer login** — marketplace shows the farmer's available listing; search,
   commodity filter, region filter and price-range filter narrow results;
   pagination caps at 100/page.
7. **Buyer sends an enquiry** — attach to the listing; confirm it appears under
   the buyer's enquiries with status `pending`.
8. **Farmer responds** — the enquiry appears in the farmer's enquiries; status
   changes to `responded`; the buyer cannot change the status (403) and cannot
   see other buyers' enquiries (404/403).
9. **Logout** — a logged-out token can no longer call `/api/auth/me` (401); the
   user is redirected to login.
10. **Admin login** — dashboard shows user/listing/enquiry/commodity counts
    matching the seeded data.
11. **Admin manages users** — deactivate the buyer: all their tokens are revoked
    and a subsequent request returns 403/401; the last admin cannot be
    deactivated.
12. **Admin manages commodities** — deactivate a commodity: it disappears from
    the public commodity list and can no longer be used in a new listing.
13. **Admin manages market prices** — create, edit, delete a price; negative
    prices / invalid dates / unknown commodity are rejected; public pages
    reflect changes.
14. **Cross-role enforcement** — a farmer hitting buyer routes, a buyer hitting
    farmer routes, and either hitting admin routes all receive 403; a token
    from user A cannot touch user B's resources.

**Production deployment smoke test** (production-mode stack: real MySQL
`agrilink_production`, `APP_DEBUG=false`, `config/route/view/event` caches,
production frontend build served statically, CORS verified):

| # | Check | Result |
| --- | --- | --- |
| 1 | `GET /` serves `index.html` (200) | PASS |
| 2 | SPA deep-link fallback `/login` serves the SPA (200) | PASS |
| 3 | JS/CSS assets load (603 kB JS, 200) | PASS |
| 4 | `GET /api/health` → `{status:ok, application:"AgriLink Ghana"}` | PASS |
| 5 | CORS preflight (OPTIONS) allows the SPA origin | PASS |
| 6 | Register farmer → 201 + token | PASS |
| 7 | Login farmer → 200 | PASS |
| 8 | Farmer creates a listing → 201 | PASS |
| 9 | Login admin (`SEED_PASSWORD`) → role `admin` | PASS |
| 10 | `GET /api/admin/dashboard` → 200 | PASS |
| 11 | Register buyer → 201 + token | PASS |
| 12 | Marketplace lists the new listing (public) | PASS |
| 13 | Market prices endpoint (public, empty DB) → 200 | PASS |
| 14 | Buyer sends enquiry → 201 | PASS |
| 15 | Protected route without token → JSON 401 | PASS |
| 16 | Farmer sees the enquiry | PASS |
| 17 | Logout invalidates the token → `/auth/me` 401 | PASS |

All 17 production smoke-test checks passed.

## 6. Security testing

`SecurityTest` covers the security posture explicitly:

- **Token bypass** — missing, garbage, malformed, and empty bearer tokens are
  rejected (401).
- **Token revocation** — a logged-out token no longer authenticates.
- **Cross-user token** — a token from user A cannot access user B's resources.
- **Role escalation** — a farmer/buyer token cannot reach admin routes (403).
- **Cross-role access** — role↔route matrix denials (403).
- **Ownership violations** — modifying/reading another user's listing or enquiry
  is denied (404/403).
- **Deactivated accounts** — login rejected (403); a valid-but-previously-issued
  token is rejected after deactivation (all tokens revoked).
- **Login throttling** — 10 attempts/minute → 429.
- **CSRF posture** — CSRF applies only to web (welcome) routes, not the bearer
  API.

Additional security behaviour verified at deployment time: unauthenticated
requests to any protected route return a **JSON 401** regardless of `Accept`
header (fixed during deployment, see defects), and `APP_DEBUG=false` means no
stack traces are exposed (404/422/500 all return clean JSON).

## 7. Test results

| Suite | Count | Status |
| --- | --- | --- |
| Backend feature + unit (`php artisan test`) | 183 tests / 682 assertions | All passing |
| Frontend (`npm run test`) | 12 tests | All passing |
| Frontend lint (`npm run lint`) | — | 0 errors (3 warnings) |
| Frontend build (`npm run build`) | — | Success (603 kB JS) |
| Production smoke test | 17 checks | All passing |

The backend suite grew from a baseline of **126 tests / 488 assertions** to
**183 tests / 682 assertions** during the QA phase and has been re-run green
after every subsequent change (technical-debt fixes and deployment hardening).

## 8. Defects found and fixed

| # | Phase | Defect | Evidence | Fix |
| --- | --- | --- | --- | --- |
| 1 | QA | Login with invalid credentials returned the default Laravel 422 shape (`{message, errors}` with no `success` key) — inconsistent with the rest of the API | `APIContractTest` envelope test | Global `ValidationException` renderer in `bootstrap/app.php` returns `{success:false, message:"Validation failed", errors}` for all API validation failures |
| 2 | QA | `GET /api/marketplace/listings?per_page=1000` returned 1000 records (no cap) | `APIContractTest` pagination cap test | `MarketplaceController@index` now caps `per_page` at 100 |
| 3 | QA | `GET /api/market-prices/history` validation errors used the default Laravel envelope (missing `success`) | `APIContractTest` error-consistency test | Covered by the global `ValidationException` renderer (same as #1) |
| 4 | QA | Farmers could create a listing referencing an **inactive** commodity | `ListingCommodityGuardTest` | `FarmerController@createListing` now validates commodity is active → 422 |
| 5 | QA | Farmers could update an existing listing to an **inactive** commodity | `ListingCommodityGuardTest` | `FarmerController@updateListing` applies the same active-commodity rule → 422 |
| 6 | QA | A deactivated user's existing (undeleted) token still authenticated and returned 200 | `SecurityTest` deactivated-user test | New `EnsureUserIsActive` middleware (registered as `user.active`, applied to the `auth:sanctum` group) → 403 |
| 7 | QA | Login endpoint had no brute-force protection | `SecurityTest` throttling test | `throttle:10,1` on `POST /api/auth/login` → 429 after 10 attempts/minute |
| 8 | QA | Token reuse after logout appeared to succeed in tests (200 on `/auth/me`) | `SecurityTest` logout test | **Test-environment artifact**, not a production bug: `AuthManager` caches guard instances across requests in one test process (`RequestGuard::user()` memoizes the user and `setRequest()` never clears it). Production serves each request in a fresh process. The test now calls `Auth::forgetGuards()` between requests to model a fresh process, which yields the correct 401 |
| 9 | Deployment | **Unauthenticated requests to protected routes returned HTTP 500** (`Route [login] not defined`) instead of 401 when the client did not send `Accept: application/json` | Production smoke test (item 15) — curl without `Accept: application/json` | `redirectGuestsTo(...)` in `bootstrap/app.php` now returns a JSON 401 `{success:false, message:"Unauthenticated."}` for guests instead of redirecting to a non-existent web login route. Verified for `/auth/me` and `/admin/dashboard` with and without the header |
| 10 | Deployment | **Seeder password fell back to `'password'` after `config:cache`** — `env('SEED_PASSWORD')` returns null once config is cached, silently downgrading the seeded admin password | Deployment optimisation step (`php artisan optimize`) | Seeders now read `config('app.seed_password', 'password')`; the value is declared in `config/app.php` (env-driven) so it survives `config:cache` |
| 11 | Deployment | **`php artisan route:cache` failed** — `/api/health` and `/` used Closure routes, which cannot be serialized | Deployment optimisation step | `/api/health` routed to new `HealthController`; `/` routed to new `WelcomeController` |
| 12 | Deployment | **Frontend env files not gitignored** — `.env` (and a future `.env.production`) would be committed | Deployment audit | `frontend/.gitignore` now ignores `.env` and `.env.*` (keeping `.env.example`) |

## 9. Known defects / limitations

- **Guard caching in tests:** within a single PHPUnit process the auth guards
  are cached; tests that assert "token no longer works after revocation" must
  call `Auth::forgetGuards()` (or use a fresh process) to observe the correct
  behaviour. This mirrors production, where every request is a separate process.
- **No browser-based E2E tests yet** — the manual scenario (Section 5) and
  production smoke test cover cross-feature integration. A Playwright/Cypress
  suite is the recommended next step.
- **No coverage thresholds enforced** — `php artisan test --coverage` requires
  Xdebug/PCOV; thresholds can be added to `phpunit.xml` once enabled.
- **Frontend test coverage is minimal** — only Login, MarketPrices, and
  ProtectedRoute are covered (tracked as TD-38).
- **Formatting:** Laravel Pint is configured but not enforced.
- **Frontend warnings:** `oxlint` reports 3 fast-refresh
  `only-export-components` warnings (intentional component+helper exports).
- **Login throttling** counts all requests to the login route (successful and
  failed), which is the standard behaviour for the `throttle` middleware.
- **No catch-all route** in the SPA — unknown client-side paths render a blank
  page (minor; tracked in FUTURE_EVOLUTION.md).
