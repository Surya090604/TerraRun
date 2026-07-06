# TerraRun — Account & Credential Setup

Here's exactly what to create, in the order you'll actually need them. Nothing here costs money except the two marked **(paid)** — don't create those until you're ready to submit to stores.

## 1. Firebase project (free) — DONE

Project `terrarun-3ed1a` exists. `google-services.json`, `GoogleService-Info.plist`, and the backend service-account key are already received and wired into the codebase (`mobile/android/app/`, `mobile/ios/Runner/`, `backend/secrets/`). Android App ID: `1:523819500937:android:5736803c26baad40440d58`.

Still outstanding from this section, once you can run Flutter locally:
- Install the FlutterFire CLI (`dart pub global activate flutterfire_cli`) and run `flutterfire configure` from inside `mobile/` — this generates `mobile/lib/firebase_options.dart`, which `main.dart` already imports and expects to exist. The app will not compile until this file is generated.
- Firebase App Distribution tester groups (`developers`/`internal-testers`/`early-users`/`qa`) still need creating in the console — see `GETTING_STARTED.md` section 1, steps 11-12.
- Cloud Messaging server key/sender ID — needed later for push notifications (Phase 3), not blocking anything now.

Apple sign-in provider is still off in Firebase Auth, on purpose — see section 3 below.

## 2. Google Cloud OAuth client (free) — DONE (automatic)

Firebase's Google provider setup created this automatically — nothing separate needed unless Google Sign-In testing fails, in which case check https://console.cloud.google.com/apis/credentials under the same project.

## 3. Apple Developer Program (paid, $99/year) — deferred, needed later

Don't set this up until you're ready — it's not needed to keep developing, and nothing here needs it (Android-only distribution per `DISTRIBUTION.md`). When you are ready for Sign in with Apple or any iOS building/signing/TestFlight:
1. https://developer.apple.com/programs/enroll/ — enroll as individual or organization.
2. Once approved, in https://developer.apple.com/account → Certificates, Identifiers & Profiles: create an **App ID** matching `com.terrarun.app`, with **Sign in with Apple** capability enabled.
3. Xcode will need your Apple ID signed in locally to manage signing — that happens on your Mac, not in this chat.

## 4. Google Play Console (paid, $25 one-time) — not used for MVP

Skipped entirely for now — see `DISTRIBUTION.md`. Distribution is GitHub Releases + direct APK + Firebase App Distribution instead.

## 5. Optional but recommended: Sentry (free tier)

https://sentry.io/signup/ → create a project (choose "FastAPI" and "Flutter" as platforms, or one org with two projects). Gives you a DSN string per project for crash/error monitoring — though note Firebase Crashlytics is already wired into the mobile app (`DISTRIBUTION.md` section 5), so Sentry would be redundant there; it'd mainly add value on the backend side. Not blocking anything.

---

## What's still needed from you

| Item | Where it's used |
|---|---|
| GitHub repo created + secrets added | `DISTRIBUTION.md` section 8 / `GETTING_STARTED.md` section 3 |
| Release keystore generated | `DISTRIBUTION.md` section 2 / `GETTING_STARTED.md` section 4 |
| Firebase App Distribution tester groups created | `GETTING_STARTED.md` section 1, steps 11-12 |
| One command run locally to generate `JWT_SECRET_KEY` | `backend/.env` already has the exact command in a comment |

No Mapbox account needed at all — see `ARCHITECTURE.md` section 4 ("Maps") for why.
