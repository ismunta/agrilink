# AgriLink Ghana — Examination Evidence

This document maps the implemented AgriLink Ghana project to the examination
requirements. For each item it states **what was required**, **how AgriLink
Ghana addresses it**, and **where the evidence lives** in the repository.

AgriLink Ghana is a digital agricultural marketplace connecting Ghanaian
farmers with buyers (Laravel 13 API + React 19 SPA + MySQL 8). The project was
carried through a full software-engineering lifecycle: problem analysis →
requirements → design → implementation → QA and testing → technical-debt audit
and hardening → production deployment and smoke testing → documentation. The
evidence below demonstrates that order, rather than code written first and
documented afterwards.

---

## 1. Problem identification

**Demonstrated by:** a problem statement that drove every feature decision,
recorded in `README.md` and reflected in the requirements.

The problem: Ghanaian smallholder farmers and buyers transact through informal,
fragmented channels with poor price transparency, no central discovery, and
unrecorded contact — leading to wasted produce, weak price discovery, and high
transaction friction.

**Evidence:**
- `README.md` → *Problem statement* (four concrete pain points).
- `REQUIREMENTS.md` §4 business rules derive directly from the identified
  problems (e.g. only *available* listings are shown; market prices are one row
  per wholesale/retail type).
- The solution scope targets the pains: listings (FR-10…FR-13), marketplace
  discovery (FR-19…FR-20), price reference (FR-22…FR-23), enquiries
  (FR-14…FR-17).

## 2. Stakeholder identification

**Demonstrated by:** an explicit stakeholder register, each with a role in the
product and key concerns.

**Evidence:**
- `REQUIREMENTS.md` §1 lists S1 Farmer, S2 Buyer, S3 Administrator, S4 Platform
  owner/investor, S5 Anonymous visitor, S6 Development team, S7 Regulators
  (indirect).
- Stakeholders are operationalised in the product: role-based accounts
  (FR-01…FR-05, FR-29), an admin moderation module (FR-24…FR-29), no-registration
  public browsing (FR-19…FR-23 for S5), and responsible data handling (S7 →
  secrets policy NFR-04, bearer-token model).

## 3. Requirements engineering

**Demonstrated by:** a structured requirements process that produced a
traceable specification rather than an implicit one.

**Evidence:**
- `REQUIREMENTS.md` contains stable identifiers (FR-01…FR-32, NFR-01…NFR-12,
  BR-01…BR-13), assumptions (A1–A8), constraints (C1–C6), and a full traceability
  matrix (§8) linking each requirement to implementation files and test evidence.
- Requirements were elicited from the problem/stakeholder analysis, then
  prioritised with MoSCoW (§7) to fit the delivery window (constraint C3).
- The lifecycle shows refinement: the QA phase and technical-debt audit
  (TESTING.md §8, TECHNICAL_DEBT.md) tightened the API contract (consistent 422
  envelope, pagination caps) after initial implementation — evidence of
  iterative requirements engineering, not a single static document.

## 4. Functional requirements

**Demonstrated by:** a complete, implemented functional-requirements set.

**Evidence:**
- 32 functional requirements (FR-01…FR-32) across six modules: auth/accounts,
  farmer, buyer, marketplace/discovery, administration, and cross-cutting API.
- Every FR maps to shipped code and tests via the traceability matrix
  (`REQUIREMENTS.md` §8). Examples: FR-10 (create listing) →
  `FarmerController::createListing` + `FarmerModuleTest`; FR-16 (send enquiry) →
  `EnquiryController::store` + `EnquiryTest`; FR-24 (admin dashboard) →
  `AdminController::dashboard` + `AdminModuleTest`; FR-31 (401/403 JSON) →
  `bootstrap/app.php` + `SecurityTest`.

## 5. Non-functional requirements

**Demonstrated by:** a defined and verified non-functional set.

**Evidence:**
- NFR-01…NFR-12 cover security, performance, availability, compatibility,
  usability, maintainability, testability, scalability headroom, and
  accessibility (`REQUIREMENTS.md` §3).
- Each is realised and verified: NFR-01 bcrypt(12) hashing; NFR-03
  `APP_DEBUG=false` verified in production smoke tests (no stack traces); NFR-04
  secrets excluded via `.gitignore` in both repos; NFR-05 `per_page` caps
  enforced and tested (`APIContractTest`); NFR-06 health endpoint + deployment
  runbook; NFR-10 automated suites (183 backend / 12 frontend tests).

## 6. Requirements prioritisation

**Demonstrated by:** an explicit, justified prioritisation scheme.

**Evidence:**
- `REQUIREMENTS.md` §7 (MoSCoW): Must (all FR-01…FR-32, core NFRs), Should,
  Could, Won't-have-this-release (explicitly deferred to the roadmap).
- The backlog priorities are cross-referenced with the technical-debt register
  (`TECHNICAL_DEBT.md` Priority summary and *Suggested next actions*), which
  sequences work before/after launch (TD-01…TD-10 pre-launch, TD-11…TD-33 in
  1.1, TD-34…TD-44 in 2.0).

## 7. Software effort estimation

**Demonstrated by:** effort-banded estimates attached to work items, tracked
against delivery.

**Evidence:**
- `TECHNICAL_DEBT.md` records an effort estimate for every item using a
  consistent scale (XS < 1h, S < 1 day, M 2–5 days, L 1–2 weeks) with a target
  release.
- The estimates are demonstrably realistic: the QA phase grew the backend suite
  from 126 → 183 tests and shipped 9 fixes (R-01…R-09) sized XS–S each; the
  deployment phase shipped 4 more fixes (R-10…R-13) sized XS–S.
- Scope was managed to the estimate envelope: features sized beyond the MVP
  window were explicitly deferred (MoSCoW *Won't*, roadmap v1.1+).

## 8. Scope management

**Demonstrated by:** controlled scope with a documented MVP boundary and
deferred work.

**Evidence:**
- `REQUIREMENTS.md` §7 (MoSCoW) + §6 constraints (C3 delivery window) define the
  MVP boundary explicitly.
- `FUTURE_EVOLUTION.md` sequences every deferred capability into concrete
  releases (v1.1…v5.0), so scope creep is prevented rather than absorbed.
- `TECHNICAL_DEBT.md` separates *Must fix before deployment* from *Can remain
  in the MVP*, i.e. known shortfalls are consciously accepted in scope rather
  than silently shipped.

## 9. Analysis

**Demonstrated by:** analysis artefacts that shaped the design and caught
issues before/alongside implementation.

**Evidence:**
- Business rules and data invariants (BR-01…BR-13) reflect domain analysis:
  1:1 user↔profile (unique index), active-commodity rule, last-admin
  protection, ownership rules.
- The QA phase's defect analysis (TESTING.md §8: 8 QA defects) and the
  codebase audit (TECHNICAL_DEBT.md: 44 items + 1 disproven false positive)
  demonstrate systematic analysis of the implementation against requirements.
- Schema evolution analysis: two data migrations (`restructure_market_prices`,
  `update_enquiry_statuses`) show the schema was analysed and corrected as the
  domain was better understood.

## 10. Design

**Demonstrated by:** documented design at system, frontend, backend, and
database level, plus a security design.

**Evidence:**
- `ARCHITECTURE.md`: system diagram, component responsibilities, frontend
  architecture (routing/guard model, data flow), backend architecture (request
  pipeline, middleware order), database architecture (full schema), and
  security decisions table.
- The design is enforced in code: middleware aliases (`role`, `user.active`) in
  `bootstrap/app.php`, the shared JSON envelope, pagination contract, and the
  `ProtectedRoute` guard on the client.
- Database design is explicit in 15 versioned migrations with FK/unique/index
  constraints (see ARCHITECTURE.md §5).

## 11. Implementation

**Demonstrated by:** the full shipped implementation.

**Evidence:**
- Backend: 9 controllers, 7 models, 2 custom middleware, 15 migrations, 8
  seeders, 7 factories, config-driven CORS/Sanctum/seed-password.
- Frontend: 20 routes, 18 pages, shared UI/components, typed services,
  `AuthContext`, 401 interceptor.
- Production-readiness changes made during implementation hardening: CORS
  config, idempotent seeders, `HealthController`/`WelcomeController` (enabling
  `route:cache`), config-safe seed password, JSON 401 for guests
  (TESTING.md §8, TECHNICAL_DEBT.md R-01…R-13).

## 12. Testing

**Demonstrated by:** a multi-layer, evidence-backed test effort.

**Evidence:**
- `TESTING.md` documents strategy, unit, integration (feature), system,
  acceptance, and security testing.
- Backend: 183 tests / 682 assertions across 15 feature + unit suites
  (auth, security, API contract, role restrictions, each module, models).
- Frontend: 12 component tests (Login validation, ProtectedRoute, MarketPrices).
- Acceptance: a 14-step manual scenario plus a 17-step production smoke test —
  all passing.
- Defects found by testing were fixed and re-verified (12 documented defects,
  TESTING.md §8).

## 13. Deployment

**Demonstrated by:** an executed and verified production deployment plus a
repeatable runbook.

**Evidence:**
- `DEPLOYMENT.md`: recommended Nginx same-origin topology, DB/user provisioning,
  env configuration, migration + reference-data seeding, optimisation,
  storage:link, frontend build, proxy/SPA configs, backups, update procedure,
  troubleshooting.
- Executed on a production-mode stack (real MySQL `agrilink_production`,
  `APP_DEBUG=false`, cached config/routes/views, production frontend build) and
  verified with a 17-check smoke test covering the full user journey.
- Deployment testing also surfaced and fixed real defects (JSON 401, seed
  password, closure routes) — evidence that deployment is treated as a first-class
  lifecycle phase, not an afterthought.

## 14. Documentation

**Demonstrated by:** a complete, cross-referenced documentation set.

**Evidence:**
- `README.md` (overview, setup, run, test, deploy)
- `REQUIREMENTS.md` (stakeholders, FR/NFR, business rules, MoSCoW, traceability)
- `ARCHITECTURE.md` (system/frontend/backend/database/security design)
- `TESTING.md` (strategy + results + known defects)
- `DEPLOYMENT.md` (runbook)
- `TECHNICAL_DEBT.md` (live register)
- `FUTURE_EVOLUTION.md` (roadmap)
- `EXAMINATION_EVIDENCE.md` (this document)
- Inline documentation: controller-level validation rules, migration comments,
  env templates (`.env.example`), and this repo's index in `README.md`.

## 15. Technical debt

**Demonstrated by:** a live, quantified debt register with repayment history and
accepted-risk decisions.

**Evidence:**
- `TECHNICAL_DEBT.md`: 44 open items (TD-01…TD-44) categorised (security,
  contract, duplication, efficiency, tests, naming…), each with cause, impact,
  priority, risk, effort, and target release.
- 13 items repaid (R-01…R-13) across the QA, audit, and deployment phases, all
  regression-verified.
- Accepted debt is explicit: e.g. bearer tokens in `localStorage` (TD-27),
  token expiry off (TD-01), unverified emails (TD-09) — documented trade-offs,
  not oversights.

## 16. Maintenance

**Demonstrated by:** maintainability practices and a maintenance-oriented
roadmap.

**Evidence:**
- Live registers make the codebase maintainable by the next developer:
  technical debt, testing commands, deployment runbook, and requirements
  traceability.
- Versioned migrations and forward-only schema changes (ARCHITECTURE.md §4)
  support safe upgrades; `DEPLOYMENT.md` §8 documents the update procedure
  (`migrate --force`, `optimize`, cache handling).
- `FUTURE_EVOLUTION.md` sequences maintenance debt (TD-04, TD-14, TD-20/TD-21,
  TD-32) into 1.1, so the codebase does not rot between feature releases.
- Known defects and their fixes are preserved in TESTING.md §8–9 so issues do
  not regress silently.

## 17. Future evolution

**Demonstrated by:** a versioned, prioritised roadmap tied to real debt.

**Evidence:**
- `FUTURE_EVOLUTION.md` defines releases 1.1 → 5.0 (notifications, improved
  search, favourites, better price history; GPS/maps, farmer verification,
  location matching; mobile app, multilingual, offline, WhatsApp; automated
  price feeds, analytics, forecasting; mobile money, logistics, contracts,
  traceability).
- Each roadmap item is connected to existing debt and assumptions (e.g. SMS
  requires queue workers TD-07; price forecasting requires deduplicated price
  data TD-06), demonstrating the roadmap is grounded in the current system
  rather than generic aspiration.

---

# Final project status

## Final feature list

**Auth & accounts** — register (farmer/buyer) with validation; login/logout;
current user; bearer tokens (Sanctum); JSON 401/403.

**Farmer** — profile management; listing CRUD + status lifecycle; received
enquiries inbox with status management; ownership isolation.

**Buyer** — enquiry sending (message + contact preference); enquiries-sent inbox;
cannot touch farmer/admin surfaces.

**Public discovery** — landing page with API health; searchable/filterable
marketplace with listing detail; market-price reference with filters and
per-commodity history chart; commodity list.

**Admin** — dashboard with stats/charts; user search/filter/activate-deactivate
(token revocation, last-admin & self-deactivation guards); listing moderation;
commodity CRUD; market-price CRUD.

**Platform** — consistent JSON envelope; pagination (capped); rate-limited
register/login; throttled brute force; CORS allow-list; production build
optimisations; health endpoint.

## Final architecture

- **Backend:** Laravel 13 REST API — controller-per-module, role/active
  middleware on route groups, Eloquent models, MySQL 8, Sanctum bearer tokens,
  shared `{success, message, data, pagination, errors}` envelope.
- **Frontend:** React 19 SPA — react-router 7 with `ProtectedRoute` guards, typed
  Axios services, `AuthContext` for session, Tailwind 4 + shadcn/Radix UI,
  hand-rolled SVG charts.
- **Deployment:** Nginx serves the SPA and proxies `/api` to Laravel (same
  origin; two-origin + CORS also verified). Detailed in `ARCHITECTURE.md` and
  `DEPLOYMENT.md`.

## Final test results

| Suite | Result |
| --- | --- |
| Backend (`php artisan test`) | **183 tests / 682 assertions — all passing** |
| Frontend (`npm run test`) | **12 tests — all passing** |
| Lint (`npm run lint`) | 0 errors (3 fast-refresh warnings) |
| Build (`npm run build`) | Success (603 kB JS / 40.9 kB CSS) |
| Production smoke test | **17/17 checks passing** |

## Deployment status

Deployed and verified on a production-mode stack:

- Production MySQL database `agrilink_production` with dedicated `agrilink_app`
  user; migrations applied; reference data seeded (1 admin + 26 commodities —
  no demo data).
- `APP_ENV=production`, `APP_DEBUG=false`, `config/route/view/event` caches,
  storage linked.
- Frontend built with a production `VITE_API_BASE_URL` (verified baked into the
  bundle, no localhost leak).
- End-to-end flow verified: health, register, login, listing creation, admin
  dashboard, marketplace visibility, public prices, enquiry, JSON 401, logout
  invalidation.
- Repeatable runbook in `DEPLOYMENT.md`.

## Known limitations

- No browser-based E2E suite (manual + smoke test coverage instead).
- Frontend tests cover only Login, MarketPrices, and ProtectedRoute (TD-38).
- No coverage thresholds enforced; Pint formatting not enforced.
- Bearer tokens in `localStorage` and no token expiry (TD-27, TD-01).
- No email verification / password reset (TD-09).
- No payment, logistics, messaging, or offline capability in the MVP.
- SPA has no catch-all route; `App.jsx`/`main.jsx` are the only untyped files.
- Single-region, English-only, single-currency (GH₵).

## Technical debt

Open register: 44 items (TD-01…TD-44) — 10 pre-launch (high), 23 MVP-safe, 11
future. Repaid: 13 items (R-01…R-13) plus TD-39 partially (runbook published).
Full details in `TECHNICAL_DEBT.md`.

## Future improvements

Versioned roadmap in `FUTURE_EVOLUTION.md`: v1.1 operational hardening (SMS,
search, favourites, price history, debt paydown), v2.0 trust & location (GPS,
farmer verification, matching), v3.0 reach (mobile, multilingual, offline,
WhatsApp), v4.0 data & intelligence (automated price feeds, analytics,
forecasting), v5.0 commerce (mobile money, logistics, contracts, traceability).

---

## Lifecycle summary

| Phase | Artefact |
| --- | --- |
| Problem & stakeholder analysis | README.md §Problem, REQUIREMENTS.md §1 |
| Requirements engineering & prioritisation | REQUIREMENTS.md (§2–§8) |
| Design | ARCHITECTURE.md |
| Implementation | backend/ + frontend/ (feature-by-feature, requirements traceable) |
| Testing & QA | TESTING.md (183 + 12 tests, 12 fixed defects) |
| Technical-debt audit | TECHNICAL_DEBT.md (44 tracked, 13 repaid) |
| Deployment | DEPLOYMENT.md + executed production smoke test (17/17) |
| Maintenance & evolution | TESTING.md §9, TECHNICAL_DEBT.md, FUTURE_EVOLUTION.md |

This demonstrates a systematic software-engineering lifecycle: requirements
drove the design, the design drove the implementation, tests verified each
requirement, and the deployment and audit phases fed refinements back into the
requirements, design, and test evidence.
