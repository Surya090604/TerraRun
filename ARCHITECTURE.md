# TerraRun — Architecture

## 1. Product shape

The core loop is **Run → Capture Territory → Defend Territory → Level Up → Repeat**. Architecturally this means the system has two first-class domains that must both be fast and correct:

1. **Identity & progression** — auth, profile, XP, levels, streaks, friends, leaderboards. Mostly conventional CRUD/read-heavy REST.
2. **Geospatial gameplay** — GPS ingestion, activity classification, H3 indexing, capture-percentage computation, ownership transfer, and real-time map state. This is the differentiated, hard part of the system and is isolated behind its own service boundary so it can be scaled/optimized independently.

## 2. High-level system diagram

```
┌─────────────────────┐        HTTPS/JWT        ┌───────────────────────────┐
│   Flutter Client     │ ───────────────────────▶│        FastAPI API        │
│ (Android / iOS)      │◀─────────────────────── │  (domain/app/infra/api)   │
└──────────┬───────────┘        WebSocket         └────────────┬──────────────┘
           │                                                    │
           │ OpenFreeMap tiles                                  ▼
           │                                        ┌───────────────────────┐
           ▼                                        │   PostgreSQL + PostGIS │
   Firebase Auth SDK                                 │  (users, runs,         │
   (Google / Apple)                                  │   territories, ...)    │
           │                                        └───────────────────────┘
           ▼                                                    │
      Firebase Cloud Messaging  ◀── push jobs ──── Redis (cache, rate limit,
                                                     pub/sub for realtime)
```

## 3. Backend — Clean Architecture

Layout (`backend/app/`):

```
domain/            Pure business entities & repository interfaces. Zero framework
                    dependencies — no SQLAlchemy, no FastAPI imports.
application/        Use cases / services that orchestrate domain objects
                    (e.g. AuthService.login_with_firebase_token()).
infrastructure/     Concrete implementations: SQLAlchemy models & repositories,
                    Firebase Admin SDK wrapper, Redis client, S3/storage adapters.
api/                FastAPI routers, request/response schemas (Pydantic),
                    dependency wiring (api/deps.py). Thin — delegates to application/.
core/               Cross-cutting: config, security (JWT), logging, exceptions,
                    rate limiting.
```

Dependency rule: `api` → `application` → `domain` ← `infrastructure`. Domain never imports outward. This is what lets us swap Postgres for something else, or swap Firebase for another IdP, without touching business logic.

### Why FastAPI + SQLAlchemy + PostGIS
- FastAPI: async-native, automatic OpenAPI/Swagger, Pydantic validation — matches the "proper validation, Swagger docs" requirement directly.
- PostGIS: territory ownership is fundamentally a geospatial query problem (point-in-polygon, nearest-neighbor, spatial joins for leaderboards-by-region). Reinventing this without PostGIS would be a mistake.
- Redis: rate limiting counters, leaderboard caching, WebSocket pub/sub fan-out, session/token blacklist.

### Why H3 (Uber's hexagonal grid) for territory
- Hexagons have uniform adjacency (6 equidistant neighbors) unlike square grids, which makes "contested border" and "capture percentage" math simpler and visually fairer.
- H3 gives us multiple resolutions for free — city-block-sized cells for gameplay, coarser cells for leaderboard aggregation — without a custom spatial index.
- It's a mature, actively maintained library (Uber, Apache 2.0) with Python (`h3-py`) and Dart bindings, avoiding a bespoke geometry system that would be a major maintenance and correctness liability.

### Database schema (implemented in `backend/app/infrastructure/database/models/`)
- `users` — identity, profile, denormalized stats (level, xp, current/longest streak) for fast home-screen reads
- `runs` — one row per run session; `route` is a PostGIS `LINESTRING(GEOGRAPHY, 4326)`
- `territories` — one row per H3 cell ever captured; `owner_id`, `capture_percentage`, `last_captured_at`, `level`, plus `boundary` geometry for map rendering
- `territory_history` — append-only ownership-change log (needed for "History" per the spec, and for anti-abuse auditing)
- `friendships` — directed follow edges (`follower_id`, `following_id`, status)
- `notifications` — polymorphic notification rows consumed by the client and sent via FCM
- `xp_history` — append-only ledger of XP grants (run distance, territory capture bonus) — source of truth for level calculation, never mutate `users.xp` directly without a corresponding ledger row
- `leaderboard_snapshots` — periodic materialized snapshots (global/country/state/city) so leaderboard reads don't hit live aggregation on every request
- `device_tokens` — FCM tokens per device, needed for push
- `sessions` — refresh-token session records (device, IP, last-seen) so "secure logout" can revoke a single device

All geospatial columns are `GEOGRAPHY` (not `GEOMETRY`) so distance/area calculations are in meters against a spherical model without manual SRID transforms, and all have GiST indexes.

## 4. Mobile — Clean Architecture, feature-first

```
mobile/lib/
├── core/                 Design system, routing, network client, env config,
│                         shared widgets/utilities used across features.
└── features/
    └── <feature>/
        ├── domain/       Entities + repository interfaces. No Flutter imports.
        ├── application/  Riverpod controllers/notifiers — feature state machines.
        ├── data/          Repository implementations, remote/local data sources,
        │                  DTOs (json_serializable) mapped to domain entities.
        └── presentation/  Screens + widgets. Reads state via Riverpod, never
                            talks to `data/` directly.
```

Each feature folder is self-contained and independently testable. `core/` never imports from `features/`.

### State management: Riverpod
Chosen over Bloc/Provider/GetX for compile-time safety with codegen, first-class async support (`AsyncNotifier`), and because it composes cleanly with `flutter_hooks` for local widget state (animation controllers, map controllers) without prop-drilling.

### Navigation: GoRouter
Declarative routing with a single `redirect` callback implementing the auth guard (unauthenticated → `/login`, authenticated-but-onboarding-incomplete → `/onboarding`, etc.) — avoids scattering `Navigator.push` auth checks across screens.

### Networking: Dio
Interceptor-based JWT attachment + automatic refresh-on-401 + typed error mapping, feeding into `Either<Failure, T>`-style repository returns (implemented via a lightweight `Result` sealed class rather than pulling in fpdart, to keep the dependency surface small).

### Maps: MapLibre + OpenFreeMap (changed from the original Mapbox plan)
The original tech stack called for Mapbox. Mapbox's signup now requires a credit card to activate even its free tier, which was a hard no. Switched to:
- **`maplibre_gl`** (pub.dev, BSD-3-Clause, maintained by maplibre.org) — a fork of the last fully open-source Mapbox GL codebase, before Mapbox's SDKs went closed-source/proprietary-licensed. API is almost source-compatible with what a Mapbox integration would have looked like, so this isn't a step down in capability — vector tiles, custom styling, symbols/layers, camera animations all work the same way.
- **OpenFreeMap** (`tiles.openfreemap.org`) as the tile provider — donation-funded, genuinely free, unlimited, and requires no signup or API key at all (not even a free-tier key). Ships a `dark` style out of the box that matches this app's dark-first design system; can be customized further via the Maputnik editor if the built-in styles need territory-specific colors later.
- No token, no account, nothing to rotate or leak — one less credential in `.env`, one less thing that can start requiring a credit card later.

## 5. Design system

Dark-first, custom (no raw Material widgets styled ad hoc). Tokens live in `mobile/lib/core/theme/`:

- `AppColors` — dark background (`#0B0D10`-family), orange primary (`#FF5A1F`-family) for run/capture actions, blue for your territory, red for enemy territory, neutral gray scale for chrome/text-secondary.
- `AppTypography` — a single modern sans (Inter, bundled) at a defined type scale (display/headline/title/body/label), never ad hoc `TextStyle` in a screen.
- `AppSpacing` — 4pt-based spacing scale (4/8/12/16/24/32/48) — no magic numbers in widget padding.
- `AppTheme` — assembles the above into `ThemeData` for both dark (default) and light.

## 6. Territory capture — algorithm (design, implementation lands in Phase 2)

1. Client streams GPS points during an active run (foreground service on Android, background location mode on iOS).
2. Points are filtered client-side: reject if implied speed > running threshold (configurable, default ~20 km/h sustained) to reject cycling/driving, reject if accuracy radius exceeds a threshold (GPS noise), reject if the point is a stationary jitter (< ~2m from last accepted point within N seconds).
3. Accepted points are batched and sent to the backend, which is the authoritative source of truth (never trust client-computed distance/territory for anything that affects ownership — prevents spoofing via modified clients).
4. Backend converts each accepted point to an H3 index at a fixed resolution (candidate: res 9, ~0.1 km² per cell — to be tuned against real-world city density in Phase 2).
5. Time spent / distance covered inside a cell during the run accumulates that cell's `capture_percentage` for the run's owner-candidate. Crossing the existing owner's threshold transfers ownership atomically (single DB transaction) and writes a `territory_history` row + triggers a notification to the previous owner.
6. Anti-spoofing (Phase 2, security-critical, will get its own design review): server-side plausibility checks (max realistic speed, GPS accuracy floor, mock-location detection on Android via `isFromMockProvider`, consistency between accelerometer step count and GPS-implied distance where available).

## 7. Real-time updates

WebSocket channel (FastAPI native WebSocket support) per user session for: territory-stolen notifications, friend-started-running events, live leaderboard position changes. Redis pub/sub fans out events across API instances so this scales horizontally.

## 8. Security posture (expanded in Phase 4, baseline now)
- JWT access tokens (short-lived, ~15 min) + refresh tokens (long-lived, rotated on use, stored hashed in `sessions`)
- Firebase ID tokens are verified server-side via Firebase Admin SDK — the backend never trusts a client-asserted user ID
- All input validated via Pydantic schemas; SQLAlchemy ORM (parameterized queries) eliminates raw-SQL injection risk
- Rate limiting per-IP and per-user on auth and run-submission endpoints
- Location data access is scoped: other users see territory ownership, never another user's raw GPS trace

## 9. Deployment
Docker Compose for local dev (`postgres+postgis`, `redis`, `api`). Production target: containerized deployment behind a managed Postgres (with PostGIS extension) and managed Redis — specific provider (Fly.io / Render / AWS / GCP) is an open decision, see ROADMAP.md open questions.
