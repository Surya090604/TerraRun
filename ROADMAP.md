# TerraRun — Project Roadmap & Checklist

Working name: **TerraRun**. A location-based multiplayer territory-conquest game that uses running as its core mechanic.

This file is the single source of truth for what's built, what's in progress, and what's next. Update it at the end of every milestone.

## How to read this file
- `[x]` = implemented with real, tested code
- `[~]` = scaffolded/stubbed, needs follow-up before production
- `[ ]` = not started
- Every unchecked item blocks App Store / Play Store submission.

---

## Phase 1 — Foundation (IN PROGRESS)

### Project initialization & architecture
- [x] Backend clean-architecture folder structure (`domain` / `application` / `infrastructure` / `api`)
- [x] Mobile clean-architecture, feature-first folder structure
- [x] Custom design system (colors, typography, spacing) — dark-first, no Material defaults
- [x] Root docs: README, ARCHITECTURE, SETUP, ROADMAP

### Database
- [x] SQLAlchemy models: Users, Runs, Territories, Friendships, Notifications, XPHistory, LeaderboardEntry, DeviceTokens, Sessions
- [x] PostGIS geometry columns on Runs (route) and Territories (H3 cell boundary)
- [x] Alembic migration environment configured
- [ ] First migration generated and applied against a running Postgres instance (needs Docker running locally — not available in this session's sandbox)
- [ ] Geospatial indexes tuned/benchmarked against real query patterns

### Backend
- [x] FastAPI app entrypoint, CORS, structured logging, global exception handling
- [x] Rate limiting middleware (slowapi + Redis backend)
- [x] JWT issuance/refresh (access + refresh token pair)
- [x] Firebase ID token verification service (Google + Apple sign-in tokens)
- [x] Auth endpoints: `POST /v1/auth/login`, `POST /v1/auth/refresh`, `POST /v1/auth/logout`
- [x] User repository (interface + SQLAlchemy implementation)
- [x] Pytest suite for auth service + health endpoint
- [x] `GET /users/me` (own profile read)
- [ ] Full users CRUD (username change, avatar upload, other users' public profiles) — next milestone
- [ ] Swagger/OpenAPI polish (tags, descriptions, examples)
- [ ] Sentry / monitoring wiring (needs a Sentry DSN — external account required)

### Mobile (Flutter)
- [x] `pubspec.yaml` with full stack: Riverpod, GoRouter, Dio, Freezed, json_serializable, flutter_hooks
- [x] Design system: `AppColors`, `AppTypography`, `AppSpacing`, `AppTheme` (dark-first, light supported)
- [x] GoRouter route table + auth-state redirect guard
- [x] Splash → Onboarding → Login → Home navigation shell
- [x] Auth feature (domain/application/data/presentation) wired to Firebase Auth (Google + Apple)
- [x] Riverpod `AuthController` with persistent session + secure token storage
- [x] Home screen skeleton (stats cards, quick-start button) with loading/empty states
- [x] Widget test (SplashScreen) + unit tests (AuthController state machine) using hand-written fakes — no Firebase/network needed to run them
- [x] Firebase project `terrarun-3ed1a` created; `google-services.json` placed at `mobile/android/app/`, `GoogleService-Info.plist` at `mobile/ios/Runner/`, backend service-account key at `backend/secrets/firebase-service-account.json` (gitignored), `backend/.env` created (JWT secret still needs you to run one command — see that file)
- [ ] `flutter create .` has **not** been run anywhere yet — the native `android/` and `ios/` folders don't exist (only the two Firebase config files above do, pre-staged at their expected paths). **You must run this locally** (Flutter SDK required) before the app builds on a device/emulator. See README.md Quickstart.
- [ ] `lib/firebase_options.dart` has **not** been generated — requires `flutterfire configure` against the real Firebase project now that it exists (see SETUP.md step 1.7 / GETTING_STARTED.md). `main.dart` already imports it; the app won't compile until it exists.
- [ ] Live Map screen — see Phase 1.5 note: Mapbox replaced with MapLibre + OpenFreeMap (no token needed at all now)
- [ ] Location & notification permission flows (needs native `android/` `ios/` projects to exist first)

### Not started (blocked on Phase 1 completion)
- [ ] GPS run-tracking engine
- [ ] H3 territory/capture engine
- [ ] Leaderboards, Friends, Notifications features
- [ ] Streak & XP systems
- [x] CI pipelines written (`.github/workflows/backend-ci.yml`, `.github/workflows/mobile-ci.yml`) — not yet run against a real repo/remote, since this session has no git remote or CI runner to verify against. The mobile workflow writes a CI-only dummy `firebase_options.dart` stub so `flutter analyze`/`flutter test` can run without a real Firebase project; replace that step once the real file is committed.
- [ ] Full test coverage (unit/widget/integration) — auth vertical slice covered on both sides; everything else in this list still needs tests as it's built

---

## Phase 2 — Run Tracking & Territory Engine (NOT STARTED)
- [ ] Foreground/background GPS tracking service (Android foreground service + iOS background location mode)
- [ ] Route recording with noise filtering (Kalman/moving-average smoothing)
- [ ] Speed-based activity classification (walk/run vs cycling/driving rejection)
- [ ] H3 indexing pipeline (GPS point → H3 cell, resolution decision)
- [ ] Capture-percentage algorithm + ownership transfer rules
- [ ] Anti-spoofing heuristics (speed caps, sensor fusion sanity checks, replay detection)
- [ ] Live map rendering of owned/enemy/neutral territory (MapLibre + OpenFreeMap)
- [ ] Finish-run summary screen with animated territory expansion

## Phase 3 — Social & Progression (NOT STARTED)
- [ ] Profiles (level, XP, stats, streaks)
- [ ] Friends (search/follow/unfollow, activity feed)
- [ ] Leaderboards (global/country/state/city/friends) with realtime updates
- [ ] Notifications (FCM): territory stolen, level up, streak reminder, friend activity
- [ ] XP & leveling curve tuning

## Phase 4 — Hardening & Release (NOT STARTED)
- [ ] Full unit/widget/integration test coverage
- [ ] Battery/performance profiling, GPS polling tuning
- [ ] Offline support & caching
- [ ] Security review (JWT handling, location privacy, input validation, rate limits)
- [ ] CI/CD fully green on GitHub Actions
- [ ] ~~Store listings, privacy policy, App Store/Play Store submission~~ — **not for MVP**, see DISTRIBUTION.md

## Phase 1.5 — Distribution Pipeline (rebrand to TerraRun done; see DISTRIBUTION.md)
- [x] Rebrand: RunRealm → TerraRun (`com.terrarun.app`), tagline "Run. Capture. Conquer.", across every doc and source file
- [x] Versioning convention documented: git tag `vX.Y.Z` ↔ `pubspec.yaml` `X.Y.Z+B`, monotonic `versionCode` from the Actions run number
- [x] `CHANGELOG.md` (Keep a Changelog format, `[Unreleased]` + draft `[0.1.0]` entries)
- [x] In-app update-check feature (`features/app_update/`) — checks GitHub Releases API, dismissible banner on Home, unit-tested (fakes + mocked `package_info_plus`/`SharedPreferences`)
- [x] `.github/workflows/mobile-release.yml` written — build signed universal APK on tag push → GitHub Release (notes from CHANGELOG.md) → Firebase App Distribution (4 tester groups)
- [x] Firebase Crashlytics + Analytics wired into `main.dart` (two-handler crash pattern) and `app_router.dart` (automatic screen-view tracking)
- [ ] **Blocked on you:** generate the release keystore (`DISTRIBUTION.md` section 2 has the exact `keytool` command) and create `github.com/Surya090604/terrarun` (section 8) — nothing in this phase can actually run until both exist
- [ ] **Blocked on `flutter create .`:** `android/app/build.gradle` doesn't exist yet to wire the signing config into (same Phase 1 gap as before)
- [ ] **New gap, tracked here:** `PRODUCTION_API_BASE_URL` — the backend isn't deployed anywhere yet (see `ARCHITECTURE.md` section 9); a release APK is buildable without this, but won't be able to talk to a real backend until it's decided and deployed
- [ ] Firebase App Distribution tester groups actually created in the Firebase console (`developers`/`internal-testers`/`early-users`/`qa`) — console-side step, can't be done from here
- [x] ~~Mapbox public token~~ — no longer needed, see Maps decision below

---

## External accounts required (see SETUP.md for step-by-step instructions)

| Service | Needed for | Cost | Status |
|---|---|---|---|
| Firebase project | Auth (Google/Apple sign-in), FCM push notifications | Free (Spark plan) | **Created** — `terrarun-3ed1a`, Android app ID `1:523819500937:android:5736803c26baad40440d58`, config files wired in |
| Google Cloud OAuth client | Google Sign-In | Free | Auto-created by Firebase's Google provider setup |
| Apple Developer Program | Sign in with Apple, iOS builds, App Store submission | $99/year | Not yet created |
| ~~Mapbox account~~ | ~~Map SDK + tiles~~ | — | **Dropped** — now requires a credit card for even the free tier. Replaced with MapLibre (open source SDK) + OpenFreeMap (free tiles, no signup ever). |
| ~~Google Play Console~~ | ~~Android publishing~~ | — | **Not used for MVP** — see DISTRIBUTION.md. Distribution is GitHub Releases + direct APK + Firebase App Distribution instead. |
| Firebase App Distribution | Closed beta / internal testing | Free (same Firebase project as Auth) | Project exists; tester groups still need creating (GETTING_STARTED.md) |
| Firebase Crashlytics + Analytics | Crash/error + usage monitoring on beta builds | Free (same Firebase project) | Code wired in; needs Crashlytics "enabled" click in console |

See `DISTRIBUTION.md` for the full MVP distribution plan (GitHub Releases, direct APK, Firebase App Distribution, CI/CD release pipeline, Android signing) — several decisions there are pending your input.

---

## Next recommended milestone
Users profile CRUD endpoints, OR the Live Map screen (nothing blocking it now that Maps needs no account at all) — your call. Meanwhile: run `flutter create .` locally and set up the GitHub repo + keystore (`GETTING_STARTED.md`) whenever you get a chance — several things are queued up waiting on both.
