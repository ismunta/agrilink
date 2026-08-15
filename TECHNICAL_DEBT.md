# AgriLink Ghana — Technical Debt Register

Date: 2026-08-13 · Reviewer: codebase-wide audit (backend `app/`, `database/`, `config/`, `routes/`; frontend `src/`)
Status: live register — items are added as they are discovered and closed as they are fixed.

## How to read this register

Each item records: **ID · Category · Location · Description · Cause · Impact · Priority · Risk · Recommended solution · Estimated effort · Target release.**

Priorities: **Critical** (must fix before deployment) → **High** → **Medium** → **Low**.
Effort: XS (< 1h) · S (< 1 day) · M (2–5 days) · L (1–2 weeks).
Target release: **1.0** (MVP), **1.1** (post-launch), **2.0** (future).

Findings are separated into:
1. **Must fix before deployment** — security, integration, data-integrity, or contract issues.
2. **Can remain in the MVP** — acceptable for launch; tracked for the next release.
3. **Future releases** — structural/strategic improvements that are safe to defer.

---

## Fixes applied during this review

These items were found during the audit and fixed immediately because the effort was small and the risk of the change low. All verified with the full test suites afterwards.

| # | Item (was) | Location | Fix applied |
| --- | --- | --- | --- |
| R-01 | **No CORS policy** — `config/cors.php` absent; browser SPA could not call the API cross-origin | `backend/config/cors.php` (new) | Added explicit CORS config; allowed origins read from `CORS_ALLOWED_ORIGINS` env |
| R-02 | **Seeders non-idempotent + hard-coded `password`** — re-running `db:seed` failed on unique constraints; shipped a guessable admin account | `database/seeders/AdminSeeder.php`, `FarmerSeeder.php`, `BuyerSeeder.php`, `CommoditySeeder.php`, `ListingSeeder.php`, `MarketPriceSeeder.php`, `EnquirySeeder.php` | `updateOrCreate`/`firstOrCreate`; seed password from `SEED_PASSWORD` env; guards so listing/price/enquiry seeders are no-ops when data exists |
| R-03 | **`JSON.parse` crash on startup** — corrupt `auth_user` in localStorage white-screens the app | `frontend/src/contexts/AuthContext.tsx` | Wrapped in try/catch; clears storage and starts logged out |
| R-04 | **401 interceptor left stale `auth_user`** — token removed but user object retained | `frontend/src/lib/api.ts` | 401 now clears both `auth_token` and `auth_user` |
| R-05 | **Stale session on token expiry** — `me()` failure was silently swallowed | `frontend/src/contexts/AuthContext.tsx` | On 401, clears user/token/storage so UI can't show a logged-in state with an invalid token |
| R-06 | **`APP_DEBUG=true` in `.env.example`** | `backend/.env.example` | Set to `false`; added `CORS_ALLOWED_ORIGINS`, `SEED_PASSWORD`, `SESSION_SECURE_COOKIE` placeholders |
| R-07 | **Unused imports** in `FarmerController` | `backend/app/Http/Controllers/Api/FarmerController.php` | Removed `Commodity` and `ValidationException` imports |
| R-08 | **1:1 user→profile not enforced** (missing UNIQUE on `user_id`) | `backend/database/migrations/2026_08_13_170000_add_unique_index_to_profile_user_id_table.php` (new) | Added unique index on `farmer_profiles.user_id` and `buyer_profiles.user_id` |
| R-09 | **Register route unthrottled** | `backend/routes/api.php` | Added `throttle:10,1` to `POST /auth/register` |

> **False positive corrected:** an initial scan claimed partial listing updates (e.g. PATCH title only) crashed with HTTP 500 because `Request::only()` would null-fill `quantity`. Verified by test — `$request->only()` returns only present keys, quantity is preserved, and a title-only update returns 200. Not a bug. The underlying model-layer validation concern is tracked as **TD-12**.

---

## Fixes applied during the production-deployment phase

Found and fixed while preparing and smoke-testing the production deployment (see
`TESTING.md` §8). All changes verified by re-running the full suites afterwards.

| # | Item (was) | Location | Fix applied |
| --- | --- | --- | --- |
| R-10 | **Unauthenticated API requests returned HTTP 500** (`Route [login] not defined`) instead of 401 when the request lacked `Accept: application/json` | `backend/bootstrap/app.php` | `redirectGuestsTo(fn (Request $r) => response()->json(['success' => false, 'message' => 'Unauthenticated.'], 401))` — guests always get a JSON 401, never a web redirect |
| R-11 | **Seed password silently defaulted to `'password'` after `config:cache`** — `env('SEED_PASSWORD')` returns null once config is cached | `database/seeders/AdminSeeder.php`, `FarmerSeeder.php`, `BuyerSeeder.php`; `config/app.php` | Seeders read `config('app.seed_password', 'password')`; new `seed_password` key declared in `config/app.php` (env-driven) so it survives caching |
| R-12 | **`php artisan route:cache` failed** — `/api/health` and `/` were Closure routes | `backend/routes/api.php`, `routes/web.php` | New `HealthController` (`__invoke`) and `WelcomeController` (`__invoke`) so all cached routes are controller-based |
| R-13 | **Frontend env files were not gitignored** — `.env` (and a future `.env.production`) would be committed, leaking the API base URL / future secrets | `frontend/.gitignore` | Added `.env` and `.env.*` (excluding `.env.example`) |

**Partially repaid:** **TD-39** (no deployment runbook) — the deployment phase
produced `DEPLOYMENT.md` (provisioning, env, migrations, Nginx config, backups,
smoke-test checklist, troubleshooting) and a verified production build. Still
open: Docker/CI and automated provisioning.

---

# Part 1 — Must fix before deployment

### TD-01 · API tokens never expire
- **Category:** Security
- **Location:** `backend/config/sanctum.php:53`; `AuthController.php:53,100`
- **Description:** `'expiration' => null` and tokens are minted with no `->expiresAt()` or abilities. A leaked token grants permanent access until logout or admin deactivation.
- **Cause:** Default Sanctum config left untouched.
- **Impact:** Stolen tokens are a persistent account-compromise vector; no re-authentication for privileged actions.
- **Priority:** High
- **Risk:** High (security)
- **Recommended solution:** Set a short-lived `sanctum.expiration` (e.g. 7 days) or mint tokens with `->expiresAt()`; add a client refresh/relogin flow. Optionally assign abilities for admin-only tokens.
- **Estimated effort:** S
- **Target release:** 1.0

### TD-02 · Error envelope only consistent for validation failures
- **Category:** API contract
- **Location:** `backend/bootstrap/app.php:29-37`
- **Description:** Only `ValidationException` is rendered with the app's `{success, message, errors}` envelope. `ModelNotFoundException`, `NotFoundHttpException`, `AuthenticationException` (401), `AuthorizationException` (403), and 500s fall through to framework defaults.
- **Cause:** The validation renderer was added (during the QA phase) without extending the same treatment to other error classes.
- **Impact:** API clients must handle two different error shapes; error codes/messages differ per endpoint.
- **Priority:** High
- **Risk:** Medium
- **Recommended solution:** Render 404/401/403/500 as `{success:false, message}` in `bootstrap/app.php` (keep the `errors` key only for 422).
- **Estimated effort:** S
- **Target release:** 1.0

### TD-03 · Sanctum cookie/stateful auth not configured for production
- **Category:** Deployment config
- **Location:** `backend/config/sanctum.php:21-26`; `.env.example` (no `SANCTUM_STATEFUL_DOMAINS`)
- **Description:** Stateful domains are hard-coded to localhost dev ports and `statefulApi()` is never enabled, so only bearer-token auth can work.
- **Cause:** Bearer-token design chosen early; production cookie mode was never wired.
- **Impact:** Either production relies on bearer tokens (and the associated localStorage/XSS exposure) or cookie auth is silently broken.
- **Priority:** High
- **Risk:** Medium
- **Recommended solution:** Decide cookie-vs-bearer explicitly; if cookies, set `SANCTUM_STATEFUL_DOMAINS` from env and enable `statefulApi()`. Document the decision in the deployment runbook.
- **Estimated effort:** S
- **Target release:** 1.0

### TD-04 · No rate limiting on write/admin endpoints
- **Category:** Security
- **Location:** `backend/routes/api.php:49-86`
- **Description:** Only login and register are throttled. Admin CRUD, enquiry creation, and listing operations are unlimited.
- **Cause:** Throttling was added opportunistically per-endpoint rather than per-group.
- **Impact:** Brute-force of admin operations, enquiry spam, and scraping are unmitigated.
- **Priority:** High
- **Risk:** Medium
- **Recommended solution:** Apply `throttle:60,1` (or stricter) to the admin route group and a dedicated limiter to `POST /listings/{listing}/enquiries`.
- **Estimated effort:** XS
- **Target release:** 1.0

### TD-05 · Latent mass-assignment: `role` and `is_active` are fillable
- **Category:** Security
- **Location:** `backend/app/Models/User.php:14`
- **Description:** `$fillable` includes `role` and `is_active`. No reachable exploit today (controllers pass explicit fields), but any future `create($request->all())`/`update($request->only())` would allow privilege escalation.
- **Cause:** Model `$fillable` mirrors all DB columns rather than trusted fields.
- **Impact:** Privilege escalation / self-deactivation if a future code path feeds request input directly to the model.
- **Priority:** Medium
- **Risk:** Low (today) / High (if refactored carelessly)
- **Recommended solution:** Move `role` and `is_active` out of `$fillable` (set them only via explicit assignments in `AuthController`/`AdminController`).
- **Estimated effort:** XS
- **Target release:** 1.0

### TD-06 · Duplicate market-price records possible
- **Category:** Data integrity
- **Location:** `backend/database/migrations/2026_08_13_131247_create_market_prices_table.php:28`
- **Description:** No uniqueness on `(commodity_id, market, price_type, price_date)`; `MarketPriceController::store()` inserts freely and the seeder bulk-inserts.
- **Cause:** Composite index exists for lookups but no unique constraint was added.
- **Impact:** Duplicate price points corrupt history charts and "latest price" logic.
- **Priority:** Medium
- **Risk:** Medium
- **Recommended solution:** Add a unique migration on `(commodity_id, market, price_type, price_date)`; dedupe existing rows; switch `store()` to `updateOrCreate`.
- **Estimated effort:** S
- **Target release:** 1.0

### TD-07 · Queue infrastructure declared but never runs
- **Category:** Deployment
- **Location:** `backend/config/queue.php:16`; `routes/console.php`
- **Description:** `QUEUE_CONNECTION=database` and job tables exist, but no worker/supervisor runs them; there are no scheduled tasks either.
- **Cause:** Skeleton config left in place without operationalising workers.
- **Impact:** Any queued job or scheduled command silently never executes in production.
- **Priority:** Medium
- **Risk:** Medium
- **Recommended solution:** Add a worker process (supervisor/systemd) to the deployment runbook, or set `QUEUE_CONNECTION=sync` for the MVP if no async jobs are planned.
- **Estimated effort:** S
- **Target release:** 1.0

### TD-08 · No trusted proxies/hosts; session cookie not flagged secure
- **Category:** Security / deployment
- **Location:** `backend/bootstrap/app.php`; `backend/config/session.php:172`
- **Description:** `trustProxies()`/`trustHosts()` are not configured and `SESSION_SECURE_COOKIE` is unset (defaults to null).
- **Cause:** No reverse-proxy/TLS setup was considered in the skeleton.
- **Impact:** Wrong client IPs for rate limiting/audit, HTTPS-scheme mis-detection, and cleartext session cookies behind a TLS-terminating proxy.
- **Priority:** Medium
- **Risk:** Medium
- **Recommended solution:** Configure trusted proxies/hosts in `bootstrap/app.php`; set `SESSION_SECURE_COOKIE=true` (env-driven) wherever TLS is used.
- **Estimated effort:** XS
- **Target release:** 1.0

### TD-09 · Email verification and password reset are not wired
- **Category:** Security / auth
- **Location:** `backend/app/Models/User.php:5` (commented-out `MustVerifyEmail`); `routes/api.php` (no reset routes)
- **Description:** Registration never sets `email_verified_at`; no verification or password-reset endpoints exist despite the infrastructure being present.
- **Cause:** Deferred feature from the initial build.
- **Impact:** Anyone can register with any email and transact; no self-service recovery; verification-dependent features are dead.
- **Priority:** Medium
- **Risk:** Medium
- **Recommended solution:** Either enable `MustVerifyEmail` + verification/reset routes before launch, or explicitly accept unverified accounts for the MVP and document it.
- **Estimated effort:** M (feature) / XS (documented decision)
- **Target release:** 1.0 (decision) / 1.1 (feature)

### TD-10 · Hard page reload on 401 discards SPA state
- **Category:** UX / robustness
- **Location:** `frontend/src/lib/api.ts:32-36`
- **Description:** The 401 interceptor does `window.location.href = '/login'`, a full reload that ignores react-router's `state={{ from }}` redirect intent and loses in-memory state. (Storage desync itself was already fixed in R-04/R-05.)
- **Cause:** Simplest possible 401 handling chosen early.
- **Impact:** Jarring UX; the "return to where you were" flow is lost.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Emit/consume an event (or store the `from` path) and let a route-level guard perform the redirect instead of a hard reload.
- **Estimated effort:** S
- **Target release:** 1.0

---

# Part 2 — Can remain in the MVP (track for next release)

### TD-11 · Public marketplace/price filters are unvalidated
- **Category:** Validation
- **Location:** `backend/.../MarketplaceController.php:18-47`; `MarketPriceController.php:16-59`
- **Description:** `min_price`, `max_price`, `commodity_id`, `date`, `search` etc. are applied straight to the query builder with no type/format validation (unlike the `history()` endpoint).
- **Cause:** Filter endpoints were built before the validation-envelope work.
- **Impact:** Malformed input can produce SQL errors or empty results; low real-world risk because the SPA sends typed values.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Validate filter params (numeric/date/exists) on all list endpoints.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-12 · Business rules enforced in the model with a raw exception
- **Category:** Poor abstraction
- **Location:** `backend/app/Models/ProduceListing.php:58-70`
- **Description:** `saving` hook throws `InvalidArgumentException` for `quantity <= 0` / negative price. Not reachable via the API (controller validation already blocks it) but would surface as HTTP 500 for any non-validated write path.
- **Cause:** Defensive rule placed at the model layer before validation existed.
- **Impact:** Confusing failure mode for future code paths; bypasses the 422 contract.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Remove the hook once `FormRequest` rules are the single source of truth; keep the model rule only if it must guard non-API writers.
- **Estimated effort:** XS
- **Target release:** 1.1

### TD-13 · Listing "soft delete" is a status enum + real hard delete
- **Category:** Data integrity / semantics
- **Location:** `backend/.../FarmerController.php:347,375-387`; `AdminController.php:218`
- **Description:** Three deletion paths with inconsistent semantics: `DELETE /listings/{id}` hard-deletes (cascading away enquiry history), `PATCH status=deleted` soft-removes, and admin flips status. No `SoftDeletes`.
- **Cause:** The status enum was overloaded to represent lifecycle state including "deleted".
- **Impact:** Audit history can be permanently lost; farmers can bypass the moderation workflow.
- **Priority:** Medium
- **Risk:** Medium
- **Recommended solution:** Adopt `SoftDeletes`; make admin removal and farmer removal soft-delete consistently; keep `status` for lifecycle only.
- **Estimated effort:** M
- **Target release:** 1.1

### TD-14 · No duplicate-enquiry protection
- **Category:** Data integrity
- **Location:** `backend/database/migrations/2026_08_13_131248_create_enquiries_table.php`
- **Description:** A buyer can submit unlimited enquiries to the same listing; no app-level or DB-level guard.
- **Cause:** Not considered during the initial schema.
- **Impact:** Enquiry spam; noisy farmer inboxes.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Block duplicate open enquiries (same `listing_id`+`buyer_id` while pending) in `EnquiryController::store()`.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-15 · Hard-coded domain vocabulary (roles, statuses, price types)
- **Category:** Hard-coded values
- **Location:** Backend `AuthController.php:23`, `RoleMiddleware.php`, `EnquiryController.php`, `AdminController.php`, models; frontend ~15 files (`fe-13`)
- **Description:** `'farmer'/'buyer'/'admin'`, `'available'/'sold'/'deleted'`, `'pending'/'responded'/'closed'`, `'wholesale'/'retail'` are raw strings in validation rules, queries, models, and UI option lists.
- **Cause:** No constants/enum classes were introduced during rapid development.
- **Impact:** Renames/typos cause silent drift (already happened once with the `'read'` status); the DB enum and validation rules can diverge.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Backend: an enum/const class per domain concept. Frontend: exported `LISTING_STATUS`, `ENQUIRY_STATUS`, `ROLES` constants, and a typed badge-variant helper.
- **Estimated effort:** M
- **Target release:** 1.1

### TD-16 · Dead scopes and relationships on models
- **Category:** Dead code
- **Location:** `backend/app/Models/User.php:60-63`, `ProduceListing.php:48-56`, `MarketPrice.php:35-71`, `FarmerProfile.php:37-40`, `BuyerProfile.php:26-29`, `Commodity.php:22-30`
- **Description:** 8 scopes and 5 relationships are never called; controllers re-implement the logic inline.
- **Cause:** Scopes/relationships added speculatively; controllers written against raw queries.
- **Impact:** Confusing model API surface; drift between intended and actual behaviour.
- **Priority:** Low
- **Risk:** Low
- **Recommended solution:** Remove unused scopes/relationships, or adopt them in controllers.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-17 · `history()` returns unbounded result sets
- **Category:** Efficiency
- **Location:** `backend/.../MarketPriceController.php:102`
- **Description:** `$query->get()` loads every matching price row with no pagination or window.
- **Cause:** Charting endpoint written for current data volumes.
- **Impact:** Memory/time grows with data volume; long history spans degrade.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Paginate, cap the date range, or downsample for charting.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-18 · Search uses non-sargable `LIKE '%…%'`
- **Category:** Efficiency
- **Location:** `MarketplaceController.php:20-23`, `MarketPriceController.php:18-24`, `AdminController.php:64-69,158-168,234-239`
- **Description:** Leading-wildcard LIKE prevents index use; search strings are unbounded.
- **Cause:** Quick-and-functional search implementation.
- **Impact:** Slow scans as data grows.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Restrict search to specific columns, bound the input length, and consider full-text indexes at scale.
- **Estimated effort:** M
- **Target release:** 2.0

### TD-19 · Marketplace search refetches on every keystroke
- **Category:** Efficiency / UX
- **Location:** `frontend/src/pages/Marketplace.tsx:67-69`, `MarketPrices.tsx`
- **Description:** Each keystroke updates filters, recreating the loader dependency and firing a full API request with no debounce.
- **Cause:** No debounce util was introduced.
- **Impact:** Request spam; lag on slow connections.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Debounce search input (~300 ms) or submit-on-Enter.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-20 · Repeated boilerplate state/error handling across pages
- **Category:** Duplication
- **Location:** 14 frontend pages (`fe-02`/`fe-25`)
- **Description:** Every data page re-implements `loading`/`error`/`data` state + a `useCallback` loader; loading UIs differ (`Skeleton` vs `LoadingState`).
- **Cause:** No shared hook was introduced.
- **Impact:** ~700 lines of duplicated, inconsistent behaviour.
- **Priority:** High
- **Risk:** Medium
- **Recommended solution:** A `useApiList`/`useFetch` hook + shared loading/empty/error composition.
- **Estimated effort:** M
- **Target release:** 1.1

### TD-21 · Pagination UI duplicated in 8 pages
- **Category:** Duplication
- **Location:** `Marketplace.tsx`, `MarketPrices.tsx`, `FarmerEnquiries.tsx`, `BuyerEnquiries.tsx`, `AdminUsers.tsx`, `AdminListings.tsx`, `AdminCommodities.tsx`, `AdminMarketPrices.tsx`
- **Description:** Identical prev/next + "Page X of Y" markup and `handlePageChange` in 8 files.
- **Cause:** Copied from the first page that needed it.
- **Impact:** UX changes must be made 8 times; drift risk.
- **Priority:** High
- **Risk:** Low
- **Recommended solution:** Shared `Pagination` component driven by a single pagination state shape.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-22 · Inconsistent client-side validation and error surfacing
- **Category:** Validation / UX
- **Location:** `Login.tsx`, `Register.tsx`, `CreateListing.tsx`/`EditListing.tsx`, `FarmerProfile.tsx`, `AdminCommodities.tsx`, `AdminMarketPrices.tsx`, `EnquiryForm.tsx` (`fe-33`/`fe-34`/`fe-35`/`fe-36`/`fe-08`)
- **Description:** Validation rules are re-implemented per form (and already drift); server errors are extracted via a duplicated `Object.values(err.response.data.errors)[0]` pattern and shown as a generic alert rather than field errors; `AdminMarketPrices` can submit `NaN`.
- **Cause:** Forms were built independently over time.
- **Impact:** Confusing UX; invalid records can be submitted; rules diverge.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Shared `validate` helpers, an `getApiErrorMessage(err, fallback)` util, and numeric guards on admin forms.
- **Estimated effort:** M
- **Target release:** 1.1

### TD-23 · Commodities list fetched on every page, uncached
- **Category:** Efficiency / duplication
- **Location:** 6 frontend files (`fe-27`); `commodityService.ts`
- **Description:** The same `getCommodities()` + state + catch block runs per page mount with no caching.
- **Cause:** No shared data layer/context.
- **Impact:** Redundant network calls; duplicated logic.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** A cached `useCommodities` hook or `CommodityContext`.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-24 · Query-string building duplicated across services
- **Category:** Duplication
- **Location:** `adminService.ts:98-108`, `marketPriceService.ts:88-103,117-125`, `enquiryService.ts:79-85`, `marketplaceService.ts:83-90`
- **Description:** Four services each hand-build `URLSearchParams` for overlapping filter keys, with slightly different coverage.
- **Cause:** Services written per endpoint without a shared util.
- **Impact:** Admin vs public filter behaviour drifts silently.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** A shared `buildQuery(params)` util.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-25 · Hard-coded values and loose types in the frontend
- **Category:** Hard-coded values / type safety
- **Location:** `lib/api.ts:3` (localhost fallback), `Marketplace.tsx:290`/`ListingDetail.tsx:101` (always-"Available" badge), `AdminMarketPrices.tsx:147` (hard-coded `'kg'`), `marketplaceService.ts:12` (`status: string`), `AuthContext.tsx:8` (`role: string`)
- **Description:** API base URL falls back to `http://localhost:8000/api`; listings always render "Available"; admin price unit is pinned to kg; `status`/`role` are loosely typed, enabling the `as any` casts.
- **Cause:** Rapid development; typing shortcuts.
- **Impact:** Misleading UI (badge), broken prod builds if env missing, and runtime-only type bugs.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Make the API base URL required at build time, render the real status badge, add a unit field (or default consistently), and tighten `status`/`role` unions.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-26 · `err: any` throughout error handlers
- **Category:** Type safety
- **Location:** 12 frontend files (`fe-50`)
- **Description:** Every catch block types the error as `any` and reaches into `err.response?.data?.errors`.
- **Cause:** Fastest path when writing catch blocks.
- **Impact:** No compile-time safety on failure paths; typos can throw inside catch.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** `unknown` + `isAxiosError` type guard (or reuse the shared error util from TD-22).
- **Estimated effort:** M
- **Target release:** 1.1

### TD-27 · Token stored in localStorage
- **Category:** Security (documented trade-off)
- **Location:** `frontend/src/contexts/AuthContext.tsx`; `lib/api.ts`
- **Description:** Bearer token + user object persist in localStorage; accessible to any injected script.
- **Cause:** Standard SPA pattern chosen for simplicity.
- **Impact:** XSS can exfiltrate tokens; mitigated only by the absence of `dangerouslySetInnerHTML` and third-party scripts.
- **Priority:** Medium
- **Risk:** Medium
- **Recommended solution:** Move to HttpOnly cookies (ties into TD-03), or keep bearer tokens but document the risk and add a Content-Security-Policy.
- **Estimated effort:** M
- **Target release:** 1.1

### TD-28 · Empty catch blocks swallow failures
- **Category:** Robustness
- **Location:** `Marketplace.tsx:48`, `MarketPrices.tsx:71`, `AdminListings.tsx:77`, `AdminMarketPrices.tsx:108` (commodity loads)
- **Description:** Commodity fetch failures are silently ignored; the dropdown just renders empty.
- **Cause:** "Best-effort" loading pattern.
- **Impact:** Users get an empty filter dropdown with no indication of failure.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Surface a lightweight error state for the filter data.
- **Estimated effort:** XS
- **Target release:** 1.1

### TD-29 · Seed data for prices/enquiries is still random
- **Category:** Seeders
- **Location:** `MarketPriceSeeder.php`, `EnquirySeeder.php`
- **Description:** Random prices, dates, companies, and statuses are generated each first run (now guarded against duplicates).
- **Cause:** Demo-data pragmatism.
- **Impact:** Demos aren't reproducible; internal inconsistencies possible.
- **Priority:** Low
- **Risk:** Low
- **Recommended solution:** Deterministic fixtures or a documented snapshot.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-30 · `region` stored as empty-string sentinel for new farmers
- **Category:** Data quality
- **Location:** `backend/.../AuthController.php:43-46`
- **Description:** Registration inserts `region => ''` because the column is NOT NULL; the profile-completeness rule is bypassed.
- **Cause:** Column NOT NULL + no collection at signup.
- **Impact:** Empty-string regions pollute region-based filtering/reporting.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** Make `region` nullable or collect it at registration/onboarding.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-31 · Misc. dead code and hygiene
- **Category:** Dead code
- **Location:** `UserProfile.tsx` (unused component), `ui/dialog.tsx` (unused wrapper), `App.css`/`react.svg`/`vite.svg`/`hero.png` (unused Vite boilerplate), `Enquiry.php:61` (`'read'` branch for removed enum value), `App.jsx:1,31` (duplicate import), `EnquiryDetail.tsx:30` (`isFarmerView` alias)
- **Description:** Unused components, assets, and dead branches from the initial scaffold.
- **Cause:** Template/skeleton leftovers; evolving code.
- **Impact:** Confusion and a few dead bytes; no runtime harm.
- **Priority:** Low
- **Risk:** None
- **Recommended solution:** Delete the unused files/assets and dead branches; drop the `@radix-ui/react-dialog` + `@radix-ui/react-slot` deps and `autoprefixer` once confirmed unused.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-32 · No coverage gate or CI for the test suites
- **Category:** Test infrastructure
- **Location:** `phpunit.xml` (no coverage config), repo root (no `.github/`)
- **Description:** A solid 183-test backend suite and a 12-test frontend suite exist but nothing enforces them on push/PR; no coverage thresholds.
- **Cause:** Tests were added (QA phase) before CI was set up.
- **Impact:** Regressions can merge unnoticed; coverage can silently drop.
- **Priority:** Medium
- **Risk:** Medium
- **Recommended solution:** Add a minimal CI workflow that runs `php artisan test` and `npm run test` on every push/PR.
- **Estimated effort:** S
- **Target release:** 1.1

### TD-33 · `users.role` has no index
- **Category:** Missing index
- **Location:** `backend/database/migrations/2026_08_13_131231_add_role_to_users_table.php`
- **Description:** `role` is filtered frequently (admin dashboards, role lists) but is unindexed.
- **Cause:** Schema authored before the admin filtering features.
- **Impact:** Full scans on admin role aggregations at scale.
- **Priority:** Low
- **Risk:** Low
- **Recommended solution:** Add an index on `users.role`.
- **Estimated effort:** XS
- **Target release:** 1.1

---

# Part 3 — Future releases (structural / strategic)

### TD-34 · Fat controllers without a service/FormRequest/Resource layer
- **Category:** Poor abstraction
- **Location:** `AdminController.php` (425 lines), `FarmerController.php` (400), `EnquiryController.php` (301), `MarketPriceController.php`
- **Description:** All logic, validation, authorization, and response formatting live in controllers; no services, policies, FormRequests, or API Resources.
- **Cause:** Rapid feature delivery; no architectural layer established.
- **Impact:** Hard to test/reuse; root cause of most duplication (422 envelopes, listing serialization, pagination, user payloads).
- **Priority:** High
- **Risk:** Medium (large refactor)
- **Recommended solution:** Introduce API Resources (first), then FormRequests, then thin services for shared business logic. Do incrementally per controller.
- **Estimated effort:** L
- **Target release:** 2.0

### TD-35 · Listing/user JSON serialized by hand in 7+ places with divergent shapes
- **Category:** Duplication
- **Location:** `FarmerController.php:110-129,188-203,230-249,307-322`, `MarketplaceController.php:55-81,108-139`, `AdminController.php:382-412`, `AuthController.php:59-64,106-111,134-139`
- **Description:** The same resource is hand-assembled with different field sets per controller.
- **Cause:** No API Resources (see TD-34).
- **Impact:** Inconsistent payloads for the same resource; every rename is multi-file.
- **Priority:** High
- **Risk:** Medium
- **Recommended solution:** `ListingResource` + `UserResource` (+ profile resources).
- **Estimated effort:** M
- **Target release:** 2.0

### TD-36 · Near-duplicate pages (enquiries, listing forms)
- **Category:** Duplication
- **Location:** `FarmerEnquiries.tsx` vs `BuyerEnquiries.tsx` (~90% identical); `CreateListing.tsx` vs `EditListing.tsx` (~90% identical)
- **Description:** Two pairs of pages share almost all code.
- **Cause:** Copied then parameterised differently.
- **Impact:** Changes must be made twice; divergence risk.
- **Priority:** High
- **Risk:** Low
- **Recommended solution:** A single `EnquiriesList` (viewer prop) and a single `ListingForm` (mode prop).
- **Estimated effort:** M
- **Target release:** 2.0

### TD-37 · `App.jsx`/`main.jsx` are untyped while the rest is strict TypeScript
- **Category:** Type safety / naming
- **Location:** `frontend/src/App.jsx`, `frontend/src/main.jsx`
- **Description:** The router (22 routes) and Home page live in a plain JSX file that bypasses the `strict` tsconfig.
- **Cause:** Scaffold was JSX; TypeScript was adopted incrementally.
- **Impact:** The highest-risk wiring in the app is the least type-checked.
- **Priority:** High
- **Risk:** Low
- **Recommended solution:** Migrate `App.jsx` and `main.jsx` to `.tsx`; split the Home page out.
- **Estimated effort:** M
- **Target release:** 2.0

### TD-38 · Frontend test coverage is minimal
- **Category:** Tests
- **Location:** `src/pages/__tests__/` (3 files), `src/components/__tests__/`
- **Description:** Only Login, MarketPrices, and ProtectedRoute are tested. Admin CRUD, enquiry lifecycle, listing forms, services, and AuthContext are untested.
- **Cause:** Test infrastructure was only recently introduced.
- **Impact:** Regressions in the most complex flows would go unnoticed.
- **Priority:** High
- **Risk:** Low
- **Recommended solution:** Prioritise service unit tests (param building), AuthContext, and the admin/enquiry flows.
- **Estimated effort:** M
- **Target release:** 2.0

### TD-39 · No deployment artifacts or runbook
- **Category:** Deployment
- **Location:** repo root (no Docker/nginx/CI/`.env.production`)
- **Description:** The only deployment guidance is `composer.json` scripts; there is no provisioning, process supervision, HTTPS, or CI.
- **Cause:** Project built for local/demo use.
- **Impact:** Every deployment is manual, untested, and hard to reproduce.
- **Priority:** High
- **Risk:** High (when the launch happens)
- **Recommended solution:** Publish a deployment runbook; add HTTPS/TLS, process supervision, env management, and (optionally) containerisation.
- **Estimated effort:** L
- **Target release:** 2.0

### TD-40 · Admin dashboard runs 13+ redundant count queries
- **Category:** Efficiency
- **Location:** `backend/.../AdminController.php:16-57`
- **Description:** The dashboard clones builders and issues many overlapping counts per load.
- **Cause:** Convenience over design; no stats service.
- **Impact:** Slow dashboard; redundant DB work.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** A stats service with a single aggregate query (or cached counts).
- **Estimated effort:** S
- **Target release:** 2.0

### TD-41 · Ghanaian market/region reference data triplicated
- **Category:** Duplication
- **Location:** `MarketPriceSeeder.php`, `MarketPriceFactory.php`, `restructure_market_prices_table.php` migration, plus region lists in 3 factories
- **Description:** The 9-market→region map and 10-region list are duplicated across six files.
- **Cause:** Reference data embedded where needed rather than centralised.
- **Impact:** The copies will drift.
- **Priority:** Medium
- **Risk:** Low
- **Recommended solution:** A config/constants class or a seeded reference table.
- **Estimated effort:** S
- **Target release:** 2.0

### TD-42 · No DB CHECK constraints on quantity/price
- **Category:** Schema
- **Location:** `produce_listings` migration (no CHECK on `quantity`/`price_per_unit`)
- **Description:** Positivity rules live only in controller validation and the model hook; raw DB writes can insert invalid data.
- **Cause:** Rule kept in the application layer.
- **Impact:** Invalid domain data possible outside Eloquent paths.
- **Priority:** Low
- **Risk:** Low
- **Recommended solution:** Add `CHECK (quantity > 0)` / `CHECK (price_per_unit >= 0)`.
- **Estimated effort:** S
- **Target release:** 2.0

### TD-43 · Unnecessary dependencies
- **Category:** Dependencies
- **Location:** `composer.json` (`laravel/pao`, `laravel/pail`), `package.json` (`@radix-ui/react-dialog`, `@radix-ui/react-slot`, `autoprefixer`)
- **Description:** Dev tooling not used by the project and unused Radix/PostCSS packages.
- **Cause:** Starter templates and speculative installs.
- **Impact:** Larger surface, version constraints, install weight.
- **Priority:** Low
- **Risk:** Low
- **Recommended solution:** Remove after confirming non-use (align with TD-31).
- **Estimated effort:** XS
- **Target release:** 2.0

### TD-44 · Miscellaneous naming and conventions
- **Category:** Naming
- **Location:** `AdminController.php:200` (`removeListing` soft-removes), `MarketPriceController.php`/`EnquiryController.php` (two different `format()` methods, inconsistent collection keys), frontend mixed `default`/named exports and quote styles
- **Description:** Misleading names and inconsistent conventions.
- **Cause:** Organic growth.
- **Impact:** Readability and onboarding friction.
- **Priority:** Low
- **Risk:** None
- **Recommended solution:** Rename to reflect behaviour; adopt one convention per file type.
- **Estimated effort:** S
- **Target release:** 2.0

---

## Priority summary

| Priority | Count | Items |
| --- | --- | --- |
| Critical | 0 open | — (the one candidate was verified as a false positive; see note under R-items) |
| High | 11 open | TD-01, TD-02, TD-03, TD-04, TD-20, TD-21, TD-34, TD-35, TD-36, TD-37, TD-38 (TD-39 partially repaid — see R-note above) |
| Medium | 18 | TD-05…TD-10, TD-11…TD-28 (subset) |
| Low | 7 | TD-16, TD-29…TD-33, TD-42…TD-44 |
| Repaid this cycle (QA + audit + deployment) | 13 | R-01…R-13 |

## Summary by status

**Repaid debt** (fixed and verified — 13 items):

- QA phase: R-01 CORS, R-02 idempotent/secure seeders, R-03 corrupt-JSON guard,
  R-04 401 clears user, R-05 stale-session clear, R-06 `.env.example` hardening,
  R-07 unused imports, R-08 unique profile index, R-09 register throttling.
- Deployment phase: R-10 JSON 401 for guests, R-11 config-safe seed password,
  R-12 closure-free routes (route:cache), R-13 frontend env gitignore.
- Partially: TD-39 (deployment runbook published).

**Accepted debt** (carried deliberately — 34 items):

- **Must fix before deployment** (TD-01…TD-10): token expiry, non-validation
  error envelopes, stateful-auth decision, admin/enquiry throttling,
  mass-assignment surface, duplicate price records, queue workers, trusted
  proxies/secure cookie, email verification, hard reload on 401.
- **Can remain in the MVP** (TD-11…TD-33): filter validation, model-level rules,
  soft-delete semantics, duplicate enquiries, hard-coded vocabulary, dead
  scopes, unbounded history, `LIKE '%…%'` search, keystroke refetch, page
  boilerplate, pagination duplication, form-validation drift, uncached
  commodities, query-string duplication, loose frontend types, `err: any`,
  token-in-localStorage (security trade-off), empty catches, random seed data,
  empty-string region, misc. dead code, no CI/coverage gate, missing role index.

**Remaining debt** (future releases — 11 items): TD-34…TD-44 (fat controllers,
hand-serialised JSON, duplicate pages, untyped entry files, minimal frontend
tests, deployment automation, redundant dashboard queries, triplicated
reference data, missing DB CHECK constraints, unnecessary dependencies,
naming/conventions).

## Snapshot — separation

| Bucket | Items |
| --- | --- |
| **Must fix before deployment** | TD-01…TD-10 (10 items) |
| **Can remain in the MVP** | TD-11…TD-33 (23 items) |
| **Future releases** | TD-34…TD-44 (11 items) |
| **Repaid** | R-01…R-13 (13 items) + TD-39 (partial) |

## Suggested next actions

1. Before launch: close TD-01 (token expiry), TD-02 (error envelopes), TD-03 (stateful-auth decision), TD-04 (admin throttling), TD-05 (mass-assignment guard) — each is ≤ 1 day.
2. In 1.1: TD-20/TD-21 (shared hook + pagination component), TD-14 (duplicate enquiries), TD-19 (search debounce), TD-32 (CI).
3. In 2.0: the structural refactors (TD-34…TD-38) — do them one controller/page at a time with the test suite as the safety net.
