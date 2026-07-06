# TerraRun — Distribution Strategy (MVP)

This supersedes the "Google Play Console" line in `ROADMAP.md`'s external-accounts table for the MVP period. **No Play Store, no App Store submission** until you decide otherwise. Distribution is Android-first, through three channels only:

1. GitHub Releases (signed APK per tagged version)
2. Direct APK download (the GitHub Release asset link — see Decisions below)
3. Firebase App Distribution (closed beta / internal testing groups)

## Decisions (locked in)

| Question | Decision |
|---|---|
| Product name | **TerraRun** (was RunRealm — renamed across the whole repo) |
| Tagline | **Run. Capture. Conquer.** |
| Android application ID / iOS bundle ID | `com.terrarun.app` |
| GitHub repo | `github.com/Surya090604/terrarun` (not created yet — see section 8) |
| Update-check source of truth | GitHub Releases API (`GET /repos/Surya090604/terrarun/releases/latest`) — no backend work |
| Direct APK download link | The GitHub Release asset URL — no separate hosting |
| Release APK build | Universal APK (`flutter build apk --release`, no `--split-per-abi`) |
| Firebase App Distribution tester groups | `developers`, `internal-testers`, `early-users`, `qa` |
| Crashlytics + Analytics | Added now, alongside the release pipeline |
| Release keystore | Doesn't exist yet — you're generating one now, see section 2 |

## Important constraint: iOS

Everything here (GitHub Releases APK, direct APK, "install unknown apps") is Android-specific — Android is the only platform that allows installing an app outside its official store. **iOS has no equivalent free path.** Even Firebase App Distribution's iOS support requires an Apple Developer Program membership ($99/year) to generate the ad hoc provisioning profile and signing certificate — there's no way around this. So: Android distribution is fully achievable now at $0 extra cost; iOS testing/distribution stays blocked until you're ready to pay for an Apple Developer account, regardless of which of the three channels above you use. Treating this MVP phase as **Android-only** unless you tell me iOS testers matter sooner.

## 1. Versioning

- Git tags: `vX.Y.Z` (semantic versioning), one tag = one release build.
- `mobile/pubspec.yaml` version field is the single source of truth: `version: X.Y.Z+B`, where `X.Y.Z` matches the tag and `B` (the Android `versionCode`) is generated from the GitHub Actions run number — monotonically increasing by construction, so it can never accidentally repeat or decrease. This matters even without Play Store yet: keeping this discipline from build #1 avoids a scramble if you ever do publish there, since Play Console hard-rejects a re-used or decreasing `versionCode`.
- `CHANGELOG.md` (Keep a Changelog format) is the source for release notes — the release workflow lifts the section matching the tag straight into the GitHub Release body.

## 2. Android signing

Generate a release keystore locally (never commit it, never share the raw file):

```bash
keytool -genkey -v -keystore terrarun-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias terrarun
```

You'll be prompted for a keystore password, your name/org details (fine to keep generic), and a key password (can match the keystore password). **Save both passwords somewhere durable — if you lose them, you cannot update the app under the same signing identity ever again**, on Android or, later, Play Store.

Then base64-encode it to paste into a GitHub secret:

```bash
base64 -i terrarun-release.jks | pbcopy   # macOS, copies to clipboard
# or, to just print it:
base64 -i terrarun-release.jks
```

Four GitHub repository secrets (Settings → Secrets and variables → Actions → New repository secret), once the repo exists (section 8):

| Secret name | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Output of the `base64` command above |
| `ANDROID_KEYSTORE_PASSWORD` | The keystore password you set |
| `ANDROID_KEY_ALIAS` | `terrarun` (matches `-alias` above, or whatever you used) |
| `ANDROID_KEY_PASSWORD` | The key password you set |

**Blocked on:** the `android/` native folder doesn't exist yet in this repo (nobody's run `flutter create .` locally — see `ROADMAP.md`). The signing config gets wired into `android/app/build.gradle` as part of that same step, since that's the first time the file exists to edit.

## 3. In-app update checker

New feature, `mobile/lib/features/app_update/`: on app open, compares the installed version (`package_info_plus`) against `GET https://api.github.com/repos/Surya090604/terrarun/releases/latest` (public, unauthenticated, no rate-limit concerns at this scale), and shows a non-blocking banner/dialog linking to the release's APK asset via `url_launcher`. Android can't silently self-update a sideloaded APK — the user still taps through the OS's "install unknown apps" confirmation, so the best we can do is make that one tap away.

## 4. Firebase App Distribution

Uses the same Firebase project already being set up for Auth/FCM (`SETUP.md` section 1) — no new account. Needs, in addition to what's already in SETUP.md:

- Firebase App Distribution enabled for the Android app in the Firebase console (free).
- Tester groups `developers`, `internal-testers`, `early-users`, `qa` created in the console (Release & Monitor → App Distribution → Testers & Groups).
- CI authentication to Firebase: I'd default to a **service account JSON** (Project settings → Service accounts → Generate new private key, same place as the backend's Firebase key from SETUP.md, but this can be the same key or a separate one scoped to App Distribution) stored as the `FIREBASE_SERVICE_ACCOUNT_JSON` GitHub secret — more durable than a personal `firebase login:ci` token that breaks if your account's session is revoked.

## 5. Firebase Crashlytics + Analytics

Two new mobile dependencies: `firebase_crashlytics`, `firebase_analytics`. Both free, both need the same Firebase project, both need enabling in the Firebase console (Crashlytics needs one crash-free run to "activate" in the dashboard — normal, not a bug if it looks empty at first). Wired via the standard two-handler pattern: `FlutterError.onError` for framework errors and `PlatformDispatcher.instance.onError` for everything else (async errors, platform channel errors), both forwarding to Crashlytics.

## 6. CI/CD pipeline

`.github/workflows/mobile-ci.yml` (exists already) stays as-is — lint/analyze/test on every push/PR, unrelated to releases.

New `.github/workflows/mobile-release.yml`, triggered on pushing a tag matching `v*.*.*`:

1. Checkout, set up Flutter, `pub get`, codegen (`build_runner build`).
2. Decode the keystore secret, write `key.properties`.
3. `flutter build apk --release` — one universal APK.
4. Upload the APK as a workflow artifact (kept for debugging regardless of what else fails downstream).
5. Create a GitHub Release for the tag, with the matching `CHANGELOG.md` section as the body, and attach the APK — via `softprops/action-gh-release` (free, open source).
6. Upload the same APK to Firebase App Distribution, targeting all four tester groups — via `wzieba/Firebase-Distribution-Github-Action` (free, open source).

Secrets this workflow needs (GitHub repo Settings → Secrets and variables → Actions): `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`, `FIREBASE_ANDROID_APP_ID` (from the Firebase console once the Android app is registered), `FIREBASE_SERVICE_ACCOUNT_JSON`. `GITHUB_TOKEN` for the Release step is provided automatically by Actions — nothing to configure.

## 7. Keeping the door open for Play Store / App Store later

- `com.terrarun.app` is locked in now as both the Android `applicationId` and iOS bundle ID — don't change it later; that breaks update continuity for anyone who's installed the app and loses any store presence continuity.
- Target a current Android `targetSdkVersion` even though Play Store compliance isn't a concern yet — retrofitting this later tends to surface permission/behavior changes that are easier to handle incrementally.
- The release workflow builds an APK now; Play Store requires an **App Bundle** (`flutter build appbundle`). Same project, same signing config, just a different build command — added when you're ready, not now.
- `versionCode` stays monotonically increasing from build #1 (section 1) — Play Console hard-rejects anything else.

## 8. Getting the GitHub repo set up

Since `github.com/Surya090604/terrarun` doesn't exist yet:

1. Create the repo at https://github.com/new — name `terrarun`, owner `Surya090604`, visibility your choice (private is fine; the release workflow works either way), **don't** initialize with a README/gitignore/license (this project already has all three, adding GitHub's would just conflict).
2. From your machine, inside this project folder:
   ```bash
   git init
   git add .
   git commit -m "Initial commit: TerraRun Phase 1 scaffold"
   git branch -M main
   git remote add origin https://github.com/Surya090604/terrarun.git
   git push -u origin main
   ```
3. Add the secrets from sections 2, 4, and 6 above under Settings → Secrets and variables → Actions.
4. Tag your first release once the mobile-release workflow exists and you're ready to test it: `git tag v0.1.0 && git push origin v0.1.0`.
