# TerraRun — Everything To Set Up Right Now (Apple deferred)

One ordered, click-by-click checklist covering every account/credential needed to get TerraRun's auth, distribution, and monitoring working. Apple Developer Program is intentionally skipped — nothing below needs it. Mapbox is gone entirely — see the note at the bottom.

Send me each credential/file as you get it (drop the file, or paste tokens in chat) and I'll wire it into the code immediately.

---

## 1. Firebase project — DONE

Project `terrarun-3ed1a` is live, Google Sign-In is enabled, and all three config files (`google-services.json`, `GoogleService-Info.plist`, backend service-account key) are received and already wired into the codebase. Android App ID `1:523819500937:android:5736803c26baad40440d58` is recorded.

Still open from this section:

1. Left sidebar → **Release & Monitor → Crashlytics** → click whatever "enable"/"get started" button appears (it just activates the dashboard; it'll look empty until the first real crash/session comes in from a build — that's normal, not broken).
2. Left sidebar → **Release & Monitor → App Distribution** → **Get started**.
3. In App Distribution, go to the **Testers & Groups** tab → **Add group**, create these four (exact names, matches the CI workflow already written): `developers`, `internal-testers`, `early-users`, `qa`. Add tester email addresses to whichever groups apply (you can add more people later).
4. Once you're ready to give CI a way to upload builds automatically: **Project settings → Service accounts → Generate new private key** (can reuse the same key already sent, or generate a fresh one) — this becomes the `FIREBASE_SERVICE_ACCOUNT_JSON` GitHub secret (section 3).
5. **Later, once `flutter create .` has been run locally**: install the FlutterFire CLI (`dart pub global activate flutterfire_cli`) and run `flutterfire configure` from inside `mobile/`. This auto-generates `mobile/lib/firebase_options.dart`, which `main.dart` already expects to exist.
6. Once you have a release keystore (section 3 below), come back and add its SHA-1 fingerprint to the Firebase Android app (Project settings → your Android app → **Add fingerprint**) — otherwise release-build Google Sign-In fails with a cryptic "DEVELOPER_ERROR" (only debug builds would work).

---

## 2. GitHub repository

1. Go to **github.com/new**.
2. Owner: `Surya090604`. Repository name: `terrarun`. Visibility: your call (private is fine — the release workflow works either way). **Don't** check "Add a README" / .gitignore / license — this project already has all three; GitHub's would conflict with what's already here.
3. Click **Create repository**.
4. On your machine, from this project's folder:
   ```bash
   git init
   git add .
   git commit -m "Initial commit: TerraRun Phase 1 scaffold"
   git branch -M main
   git remote add origin https://github.com/Surya090604/terrarun.git
   git push -u origin main
   ```
5. In the new repo: **Settings → Secrets and variables → Actions**. This is where every secret below gets added (New repository secret, one at a time), including `FIREBASE_ANDROID_APP_ID` = `1:523819500937:android:5736803c26baad40440d58` and `FIREBASE_SERVICE_ACCOUNT_JSON` from section 1.

---

## 3. Release signing keystore

This one you generate yourself on your own machine — nobody else should ever hold this file or its passwords.

1. Open a terminal, run:
   ```bash
   keytool -genkey -v -keystore terrarun-release.jks \
     -keyalg RSA -keysize 2048 -validity 10000 \
     -alias terrarun
   ```
2. You'll be prompted for: a keystore password (pick one, write it down somewhere durable — a password manager, not a sticky note), your name/organization details (anything reasonable, doesn't need to be legally exact), and a key password (fine to reuse the keystore password).
   **If you lose these passwords or the file, you can never update the app under the same identity again** — back this up somewhere safe (password manager + a private cloud folder, not just your Downloads folder).
3. Base64-encode it so it can go into a GitHub secret:
   ```bash
   base64 -i terrarun-release.jks          # prints it — copy the output
   # or, on a Mac, copy straight to clipboard:
   base64 -i terrarun-release.jks | pbcopy
   ```
4. Add these four GitHub repository secrets (section 2, step 5):

   | Secret name | Value |
   |---|---|
   | `ANDROID_KEYSTORE_BASE64` | the base64 output from step 3 |
   | `ANDROID_KEYSTORE_PASSWORD` | your keystore password |
   | `ANDROID_KEY_ALIAS` | `terrarun` |
   | `ANDROID_KEY_PASSWORD` | your key password |

5. Also get this keystore's **SHA-1 fingerprint** and add it to the Firebase Android app (section 1, step 6) so release builds can use Google Sign-In too, not just debug builds:
   ```bash
   keytool -list -v -keystore terrarun-release.jks -alias terrarun
   ```
   Look for the line starting `SHA1:` and paste that value into Firebase console → Project settings → your Android app → **Add fingerprint**.

---

## Maps: nothing to set up

Mapbox was dropped entirely — it now requires a credit card just to activate its free tier. Switched to MapLibre (open source SDK, no account) + OpenFreeMap (free tile hosting, no signup, no API key, ever). Zero setup needed here — see `ARCHITECTURE.md` section 4 ("Maps") if you want the full reasoning.

## Skipped for now (Apple)

Nothing here needs the Apple Developer Program ($99/year) — that's only required for Sign in with Apple to fully work and for any iOS building/signing/TestFlight distribution. Whenever you're ready for iOS testers, tell me and I'll walk through `SETUP.md` section 3.

---

## What's still missing after all of the above (can't be done from setup alone)

- `flutter create .` still needs to be run locally (Flutter SDK required) — generates `android/`/`ios/` folders; the Firebase config files are already pre-staged at the paths those folders will have.
- The backend isn't deployed anywhere yet — release builds need a real `PRODUCTION_API_BASE_URL` to be useful to testers; that's a separate decision (hosting provider) we haven't made yet.
- `backend/.env`'s `JWT_SECRET_KEY` is still a placeholder — run the command in that file's comment and paste the result in.

## Quick reference: what's left to send me, in order of urgency

1. Confirmation the GitHub repo + secrets are set up (I don't need the secret values themselves — just tell me it's done)
2. Release keystore's SHA-1 fingerprint (for Firebase)
3. Whenever decided: which backend hosting provider you want to use
