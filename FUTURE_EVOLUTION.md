# AgriLink Ghana — Future Evolution Roadmap

This document describes the planned evolution of AgriLink Ghana after the 1.0
MVP. It is a roadmap only — **no items below are implemented in the current
release**. Where a feature relates to an existing technical-debt item
(`TD-xx`) or a non-functional requirement (`NFR-xx`), it is referenced so the
roadmap and the debt register stay consistent.

Priorities for each release: **Must** (committed) / **Should** (planned) /
**Could** (candidate).

---

## Version 1.1 — Operational hardening

Shortly after launch; focuses on retention, notification, and reducing the
biggest MVP frictions.

### SMS notifications
- Notify a buyer when a farmer responds to their enquiry, and a farmer when a
  new enquiry arrives. Ghana is highly SMS-centric, so an SMS gateway
  (e.g. Africa's Talking / Twilio) fits local usage better than email alone.
- Requires: a notification queue worker (see TD-07) and a chosen provider.
- Priority: **Must**.

### Improved search
- Debounce marketplace/price search (~300 ms) instead of refetching per
  keystroke (TD-19).
- Validate and bound filter inputs on all list endpoints (TD-11).
- Optionally add column-restricted full-text search to replace non-sargable
  `LIKE '%…%'` (TD-18).
- Priority: **Should**.

### Favourites
- Let buyers "favourite" listings for later reference; add a "Saved" view under
  the buyer account. Lightweight: a `favourites` table or pivot on listings.
- Priority: **Should**.

### Better price history
- Paginate / downsample the price-history endpoint (TD-17) and enrich the chart
  (period selector, wholesale vs retail comparison, market comparison).
- Priority: **Could**.

### Also in 1.1 (quality of life)
- Duplicate-enquiry protection for the same open listing (TD-14).
- Shared data-fetch hook + pagination component to collapse ~700 duplicated
  lines (TD-20/TD-21).
- Email verification and password reset for accounts (TD-09).
- CI pipeline that runs both test suites on every push/PR (TD-32).
- Admin/enquiry rate limiting (TD-04) and token expiry (TD-01).

---

## Version 2.0 — Trust and location

### GPS / maps
- Capture farm and buyer locations (reverse-geocoded regions/districts) and
  render listings on an interactive map (e.g. Leaflet/MapLibre, no vendor lock).
- Priority: **Must**.

### Farmer verification
- Identity verification (government ID, farm-visit confirmation) with a
  "Verified farmer" badge. Reduces buyer risk and supports the traceability
  ambitions of v5.0.
- Requires an admin review workflow and optional photo upload.
- Priority: **Must**.

### Location-based matching
- Rank search results by distance from the buyer; "near me" filters; delivery
  range on listings.
- Priority: **Should**.

### Also in 2.0 (structural)
- The refactor of fat controllers, hand-serialised JSON, and duplicated pages
  into Resources / FormRequests / services (TD-34, TD-35, TD-36).
- Migrate `App.jsx`/`main.jsx` to strict TypeScript and add route-level code
  splitting (TD-37).
- Expand frontend test coverage (TD-38).
- Add CI/CD + containerisation for reproducible deploys (TD-39 remainder).

---

## Version 3.0 — Reach

### Mobile application
- A native (or PWA-first) app for Android/iOS, reflecting the primary access
  pattern (mobile-first browsing; assumption A1).
- Priority: **Must**.

### Multilingual support
- English, Twi, and other Ghanaian languages (assumption A8). Requires
  backend localisation (Laravel `lang/`) and an i18n layer in the frontend.
- Priority: **Should**.

### Offline capability
- Cache listings/prices for offline browsing and queue enquiry sends for
  retry when connectivity returns (addresses assumption A1).
- Priority: **Should**.

### WhatsApp integration
- "Send via WhatsApp" deep links for listings and a lightweight bot for enquiry
  creation — very high adoption channel for this audience.
- Priority: **Should**.

---

## Version 4.0 — Data & intelligence

### Automated agricultural-price data integration
- Ingest price feeds from published sources (MoFA, market boards) instead of
  manual admin entry; scheduled import jobs and a source audit trail.
- Priority: **Must**.

### Analytics
- Product analytics for the platform owner: listings, enquiries, conversion
  funnels, regional activity, seasonal demand — building on the admin dashboard
  (TD-40) with a real stats service.
- Priority: **Should**.

### Price forecasting
- Time-series forecasting of commodity prices using the accumulated history
  (a prerequisite is the cleaner, deduplicated price data from TD-06).
- Priority: **Could**.

---

## Version 5.0 — Commerce

### Mobile money
- On-platform payments via mobile money (MoMo) — e.g. MTN MoMo API — with
  escrow/fulfilment states on enquiries.
- Priority: **Must**.

### Logistics
- Transport matching (third-party courier/vehicle integration) for bulk
  produce; delivery tracking per transaction.
- Priority: **Should**.

### Digital contracts
- Standardised, generated sale agreements (quantity, price, quality, delivery
  window) agreed in-app before fulfilment.
- Priority: **Should**.

### Traceability
- Lot-level traceability from farm to buyer (origin, harvest date, handling)
  — building on the v2.0 farmer-verification data.
- Priority: **Should**.

---

## Sequencing rationale

The order follows dependencies and de-risking:

1. **1.1** hardens what 1.0 already does (notifications, search, duplicates,
   debt) with no new architectural commitments.
2. **2.0** introduces location and trust, which unlock meaningful matching.
3. **3.0** widens reach (mobile, language, offline, WhatsApp).
4. **4.0** turns accumulated data into a moat (automated feeds, analytics,
   forecasting).
5. **5.0** monetises and completes the commerce loop (payments, logistics,
   contracts, traceability).

Each release is expected to carry its own testing phase (per TESTING.md) and to
pay down a defined slice of the technical-debt register (TECHNICAL_DEBT.md)
before adding features.
