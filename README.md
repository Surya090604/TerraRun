# TerraRun

**Run. Capture. Conquer.** TerraRun turns running into a persistent, multiplayer strategy game: run → capture territory → defend it → level up → repeat.

This is not a fitness tracker. It's a location-based multiplayer game that happens to use running as its input.

## Repository layout

```
RunClub/
├── backend/          FastAPI + PostgreSQL/PostGIS + Redis API server
├── mobile/            Flutter client (Android + iOS)
├── ARCHITECTURE.md    System design, data flow, and key technical decisions
├── SETUP.md           Step-by-step account/credential setup (Firebase, etc.)
└── ROADMAP.md         Living checklist of what's built vs. pending
```

## Status

Phase 1 (foundation) is in progress. See `ROADMAP.md` for the authoritative, up-to-date checklist — read that before assuming a feature exists.

## Quickstart — Backend

Requires Docker and Docker Compose.

```bash
cd backend
cp .env.example .env        # fill in secrets — see SETUP.md
docker compose up --build
```

API docs (Swagger) will be at `http://localhost:8000/docs` once running. Run tests with:

```bash
docker compose exec api pytest
```

## Quickstart — Mobile

Requires the Flutter SDK (stable channel) and Xcode (for iOS) and/or Android Studio (for Android). **This has not been run yet in this session** — the native `android/` and `ios/` folders don't exist until you run `flutter create` locally (see below).

```bash
cd mobile
flutter create --org com.terrarun --project-name terrarun . --platforms=android,ios
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs   # generates freezed/json_serializable code
flutter run
```

Then copy `.env.example` to `.env` and fill in Firebase config — see `SETUP.md`. No Mapbox account needed (see `ARCHITECTURE.md` section 4, "Maps").

## Tech stack

**Frontend:** Flutter, Riverpod, GoRouter, Dio, Freezed, json_serializable, flutter_hooks
**Backend:** FastAPI, SQLAlchemy, Alembic, PostgreSQL + PostGIS, Redis, JWT
**Maps:** MapLibre + OpenFreeMap (free, no account needed — see `ARCHITECTURE.md`)
**Auth:** Firebase Authentication (Google + Apple sign-in)
**Notifications:** Firebase Cloud Messaging
**Infra:** Docker, Docker Compose, GitHub Actions

## Contributing / development rules

See `ARCHITECTURE.md` for the clean-architecture conventions every feature must follow (`domain` / `application` / `data` / `presentation` on mobile; `domain` / `application` / `infrastructure` / `api` on backend). No feature is merged without tests. No unresolved warnings. No TODOs left in place of a real implementation — if something's missing, it's tracked explicitly in `ROADMAP.md` instead.
