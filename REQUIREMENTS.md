# AgriLink Ghana — Requirements Specification

This document records the requirements for the AgriLink Ghana MVP. Requirements
carry stable identifiers (FR-xx / NFR-xx / BR-xx) that are referenced by the
traceability matrix at the end and by the test suites.

---

## 1. Stakeholders

| ID | Stakeholder | Role in the product | Key concerns |
| --- | --- | --- | --- |
| S1 | **Farmer** | Primary user — publishes produce, responds to buyers | Simple listing workflow, visibility of their produce, useful buyer contact |
| S2 | **Buyer** | Primary user — finds produce, contacts farmers | Search/filter that finds the right produce, reliable seller information, price reference |
| S3 | **Administrator** | Platform operator — moderates and reports | Account control, content moderation, platform-level statistics |
| S4 | **Platform owner / investor** | Funds and operates the service | Viable MVP, low operational overhead, path to monetisation (fees, mobile money, logistics) |
| S5 | **Anonymous visitor** | Casual user — browses before registering | No-paywall browsing of listings and prices |
| S6 | **Development team** | Builds and maintains the product | Clear contract, testability, documented code, manageable technical debt |
| S7 | **Regulators (indirect)** | Concerned with fair trading and data protection | Data handled responsibly; no personal data exposed unnecessarily |

## 2. Functional requirements

### 2.1 Authentication & accounts (FR-AUTH)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-01 | The system shall allow a visitor to register as a **farmer** or **buyer** with name, email, and password (min 8 chars, confirmed). | Must |
| FR-02 | The system shall reject registration with a duplicate email or invalid role with a 422 response. | Must |
| FR-03 | The system shall create the role-specific profile (farmer or buyer) at registration so the user can proceed immediately. | Must |
| FR-04 | The system shall allow a registered user to log in with email/password and receive a bearer token. | Must |
| FR-05 | The system shall reject login with incorrect credentials (401) and with a deactivated account (403). | Must |
| FR-06 | The system shall allow an authenticated user to log out, revoking the issued token. | Must |
| FR-07 | The system shall expose the current user (`GET /api/auth/me`) to authenticated users. | Must |
| FR-08 | The system shall rate-limit login and registration (10 requests/minute). | Must |

### 2.2 Farmer workflows (FR-FARM)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-09 | A farmer shall view and update their profile (phone, region, district, farm name, size, unit). | Must |
| FR-10 | A farmer shall create a produce listing with commodity, title, description, quantity, unit, price per unit, region, district, and optional availability date. | Must |
| FR-11 | A listing shall only reference an **active** commodity (422 otherwise). | Must |
| FR-12 | A farmer shall list, view, edit, delete, and change the status of their own listings. | Must |
| FR-13 | A farmer shall not be able to modify another farmer's listings (ownership enforced). | Must |
| FR-14 | A farmer shall see enquiries received on their listings and respond/update their status (`pending`/`responded`/`closed`). | Must |
| FR-15 | A farmer shall only update status on enquiries that belong to their own listings. | Must |

### 2.3 Buyer workflows (FR-BUY)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-16 | A buyer shall send an enquiry to an available listing with a message and contact preference (phone/email/both). | Must |
| FR-17 | A buyer shall see the enquiries they have sent, filtered by status and paginated. | Must |
| FR-18 | A buyer shall not create listings or view farmer-only resources (403). | Must |

### 2.4 Marketplace & discovery (FR-MKT)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-19 | The system shall expose all **available** listings publicly with search, commodity, region, and price-range filters and pagination (max 100/page). | Must |
| FR-20 | The system shall expose a public listing detail view including farmer information. | Must |
| FR-21 | The system shall expose active commodities publicly (for filters and forms). | Must |
| FR-22 | The system shall expose wholesale/retail market prices publicly with filters (commodity, market, region, type, date, price range). | Must |
| FR-23 | The system shall expose per-commodity price history for a selected commodity. | Must |

### 2.5 Administration (FR-ADM)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-24 | The system shall provide an admin dashboard with platform statistics (users, farmers, buyers, admins, listings by status, enquiries by status, commodities). | Must |
| FR-25 | An admin shall search and filter users and activate/deactivate them; deactivation revokes their tokens; the last active admin cannot be deactivated. | Must |
| FR-26 | An admin shall search and filter listings and remove (soft-delete) any listing. | Must |
| FR-27 | An admin shall create, update, activate/deactivate, and delete commodities. | Must |
| FR-28 | An admin shall create, update, and delete market prices (wholesale/retail). | Must |
| FR-29 | Admin routes shall be accessible only to users with the `admin` role (403 otherwise). | Must |

### 2.6 Cross-cutting API (FR-API)

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-30 | All API responses shall use a consistent envelope: `success`, optional `message`, `data`, `pagination`, and `errors` (422 only). | Must |
| FR-31 | Protected API routes shall return 401 (JSON) for unauthenticated requests and 403 for unauthorised roles/ownership violations. | Must |
| FR-32 | The system shall expose a health-check endpoint (`GET /api/health`). | Must |

## 3. Non-functional requirements

| ID | Category | Requirement | Priority |
| --- | --- | --- | --- |
| NFR-01 | **Security** | Passwords shall be stored hashed (bcrypt, rounds 12). | Must |
| NFR-02 | **Security** | API access shall be protected by bearer tokens (Sanctum), revoked on logout and on admin deactivation. | Must |
| NFR-03 | **Security** | `APP_DEBUG` shall be disabled and stack traces shall not be exposed in production. | Must |
| NFR-04 | **Security** | Secrets (`.env*`, `APP_KEY`, DB credentials) shall never be committed to the repository. | Must |
| NFR-05 | **Performance** | List endpoints shall be paginated; `per_page` shall be capped (100 for marketplace, 20 for admin lists). | Must |
| NFR-06 | **Availability** | The platform shall expose a health-check endpoint and deployable configuration (see DEPLOYMENT.md). | Must |
| NFR-07 | **Compatibility** | The SPA shall run in current evergreen browsers; the API shall be platform-independent JSON over HTTP. | Must |
| NFR-08 | **Usability** | The SPA shall provide clear loading, empty, and error states on data pages, and client-side form validation. | Must |
| NFR-09 | **Maintainability** | Backend logic shall be organised in controllers with a consistent validation/envelope pattern; the frontend shall use strict TypeScript. | Should |
| NFR-10 | **Testability** | The backend shall have a repeatable automated test suite runnable with `php artisan test` (in-memory SQLite); the frontend with `npm run test`. | Must |
| NFR-11 | **Scalability (headroom)** | Queries shall use indexes on filtered columns; search shall be bounded (see technical debt TD-18 for future full-text). | Should |
| NFR-12 | **Accessibility** | UI shall use semantic markup and accessible Radix-based controls; colour-coded statuses shall also be labelled with text. | Should |

## 4. Business rules

| ID | Rule | Enforcement point |
| --- | --- | --- |
| BR-01 | A user has exactly one role: `farmer`, `buyer`, or `admin`. | DB enum + registration/role validation + `RoleMiddleware` |
| BR-02 | A user may have at most one farmer or buyer profile (1:1 with user). | Unique index on `farmer_profiles.user_id` and `buyer_profiles.user_id` |
| BR-03 | A listing may only reference an active commodity. | `FarmerController::createListing` / `updateListing` (422) |
| BR-04 | Listing quantity must be > 0 and price per unit ≥ 0. | Controller validation + model `saving` guard |
| BR-05 | Listing lifecycle status is one of `available`, `sold`, `deleted`. | DB enum + `updateListingStatus` validation |
| BR-06 | An enquiry may only be sent against an `available` listing. | `EnquiryController::store` |
| BR-07 | Enquiry status is one of `pending`, `responded`, `closed`. | DB enum + `updateStatus` validation |
| BR-08 | Only the farmer owning a listing may manage its enquiry status. | Ownership check in `EnquiryController::updateStatus` (403) |
| BR-09 | A deactivated user cannot log in or use any token. | `EnsureUserIsActive` middleware (403) + deactivation revokes tokens |
| BR-10 | The last active administrator cannot be deactivated. | `AdminController::updateUserStatus` (422) |
| BR-11 | A user cannot deactivate their own account. | `AdminController::updateUserStatus` (422) |
| BR-12 | Market prices are one row per `(commodity, market, price_type, date)` with `price_type` in `wholesale`/`retail`. | Validation + schema (unique constraint is tracked debt TD-06) |
| BR-13 | Public marketplace/price lists only show `available` listings and `active` commodities. | Query filters |

## 5. Assumptions

- **A1 — Connectivity:** Farmers/buyers have intermittent-but-adequate web access; no offline-first requirement for the MVP.
- **A2 — Mobile-first browsing:** The primary access device is a phone browser, so the SPA is responsive, but a native app is out of scope (see FUTURE_EVOLUTION.md v3.0).
- **A3 — Currency/units:** Prices are in Ghana cedis (GH₵) and units are commodity-appropriate strings (kg, bags, crates, tons); no multi-currency support in the MVP.
- **A4 — Verification:** Farmer identity is not independently verified in the MVP; account verification via email is explicitly deferred (documented debt TD-09).
- **A5 — Payment:** Transactions, payment, and logistics are handled outside the platform in the MVP (roadmap v5.0).
- **A6 — Price data:** Market prices are entered by administrators from published sources; automated price-data integration is out of scope (roadmap v4.0).
- **A7 — Scale:** Initial user volume is modest; single-server deployment is sufficient (roadmap v2.0+ for scaling).
- **A8 — Language:** The MVP is English-only (multilingual in roadmap v3.0).

## 6. Constraints

- **C1 — Technology:** Backend is Laravel/PHP 8.3 + MySQL; frontend is React/TypeScript. Chosen for team familiarity and fast delivery.
- **C2 — Auth model:** Bearer tokens (Sanctum) in the MVP; cookie-based session auth was considered and deferred (TD-03). Consequences: tokens live in `localStorage` on the client (documented risk TD-27).
- **C3 — Delivery window:** The MVP was delivered within a fixed schedule; feature scope was controlled via MoSCoW prioritisation (below).
- **C4 — Infrastructure:** Deployment targets a single Linux host (Nginx + PHP-FPM + MySQL). No containerisation in the MVP.
- **C5 — Email/messaging:** No outbound SMS/email automation in the MVP; `MAIL_MAILER=log` in development (roadmap v1.1).
- **C6 — Regulatory:** No payment or data-protection licensing applies to the MVP because no money movement or PII-heavy processing occurs on-platform.

## 7. MoSCoW prioritisation

### Must have (MVP)
FR-01…FR-32; NFR-01…NFR-08, NFR-10.

Rationale: every "Must" requirement maps to a shipped, tested feature and the
platform cannot operate without it (auth, listings, marketplace, prices,
enquiries, admin moderation, API contract).

### Should have
NFR-09, NFR-11, NFR-12.

### Could have
- Profile completeness rating / onboarding prompts (deferred — see TD-30)
- Duplicate-enquiry protection (deferred — TD-14)
- Shared pagination component and data-fetch hook (deferred — TD-20/TD-21)

### Won't have (this release)
- SMS/email notifications (v1.1)
- Favourites, richer price history (v1.1)
- GPS/maps and farmer verification (v2.0)
- Native mobile app, multilingual, offline, WhatsApp (v3.0)
- Automated price feeds, analytics, forecasting (v4.0)
- Mobile money, logistics, contracts, traceability (v5.0)

## 8. Requirements traceability

Each functional requirement is traced to its implementation and its automated
test evidence.

| Requirement | Backend implementation | Frontend implementation | Test evidence |
| --- | --- | --- | --- |
| FR-01, FR-02, FR-03 | `AuthController::register` (`backend/app/Http/Controllers/Api/AuthController.php`) | `src/pages/Register.tsx`, `authService.register` | `AuthenticationTest`, `APIContractTest`, `Login.test.tsx` (validation) |
| FR-04, FR-05 | `AuthController::login` | `src/pages/Login.tsx`, `authService.login` | `AuthenticationTest`, `SecurityTest` (throttle/deactivated), `Login.test.tsx` |
| FR-06, FR-07 | `AuthController::logout`, `AuthController::me` | `AuthContext.logout`, interceptor | `AuthenticationTest`, `SecurityTest` (revocation) |
| FR-08 | `throttle:10,1` on register/login (`backend/routes/api.php`) | — | `SecurityTest` (429) |
| FR-09 | `FarmerController::profile/updateProfile` | `src/pages/FarmerProfile.tsx` | `FarmerModuleTest` |
| FR-10, FR-11, FR-12, FR-13 | `FarmerController` listing methods | `src/pages/FarmerListings.tsx`, `CreateListing.tsx`, `EditListing.tsx` | `FarmerModuleTest`, `ListingCommodityGuardTest` |
| FR-14, FR-15 | `EnquiryController` farmer endpoints | `src/pages/FarmerEnquiries.tsx`, `EnquiryDetail.tsx` | `EnquiryTest`, `RoleRestrictionTest` |
| FR-16, FR-17, FR-18 | `EnquiryController` buyer endpoints | `src/components/EnquiryForm.tsx`, `BuyerEnquiries.tsx`, `EnquiryDetail.tsx` | `BuyerModuleTest`, `EnquiryTest`, `RoleRestrictionTest` |
| FR-19, FR-20 | `MarketplaceController::index/show` | `src/pages/Marketplace.tsx`, `ListingDetail.tsx` | `MarketplaceTest`, `APIContractTest` (pagination cap) |
| FR-21 | `CommodityController::index` | `src/services/commodityService.ts` | `CommodityTest` |
| FR-22, FR-23 | `MarketPriceController` public methods | `src/pages/MarketPrices.tsx` | `MarketPriceTest`, `MarketPrices.test.tsx` |
| FR-24…FR-29 | `AdminController`, `MarketPriceController` admin methods | `src/pages/AdminDashboard.tsx`, `AdminUsers.tsx`, `AdminListings.tsx`, `AdminCommodities.tsx`, `AdminMarketPrices.tsx` | `AdminModuleTest`, `MarketPriceTest`, `RoleRestrictionTest`, `SecurityTest` |
| FR-30, FR-31 | Global `ValidationException` renderer + `redirectGuestsTo` (`backend/bootstrap/app.php`), `RoleMiddleware`, `EnsureUserIsActive` | `src/lib/api.ts` interceptor, `ProtectedRoute.tsx` | `APIContractTest`, `SecurityTest`, `ProtectedRoute.test.tsx` |
| FR-32 | `HealthController` (`GET /api/health`) | `src/services/healthService.ts` (Home page status card) | Deployment smoke test (`/api/health`) |

Non-functional requirements trace to configuration and infrastructure rather
than a single feature: NFR-01 (bcrypt rounds in `config/hashing.php`),
NFR-02 (Sanctum + revocation logic), NFR-03 (`.env.production`, `APP_DEBUG=false`,
verified in deployment smoke tests), NFR-04 (`.gitignore` — both repos),
NFR-05 (`per_page` caps in controllers), NFR-10 (test suites above).
