# Nearbae Mobile App

Flutter 3.50 app (`com.nearbae.app`) using `package:material_ui`, BLoC, and clean architecture. Single Firebase project (`nearbae-in`), no flavors (ADR 0014).

## Run locally

From `apps/mobile/`:

```bash
cp config/local.example.json config/local.json
# Fill GOOGLE_SERVER_CLIENT_ID (Firebase Console → Auth → Google → Web SDK config)
# On a USB Android device, forward the local API port first:
adb reverse tcp:3000 tcp:3000
flutter run --dart-define-from-file=config/local.json
```

On Windows, if `adb` is not on `PATH`, run it from `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`.

## Folder structure

```
lib/
├─ main.dart                  # Entrypoint
├─ app/                       # App shell: router/, theme/, widgets/
├─ core/                      # Shared infrastructure:
│  ├─ config/                 # Dart-define env & app info
│  ├─ di/                     # get_it + injectable setup
│  ├─ errors/                 # AppFailure & Result<T, AppFailure>
│  ├─ l10n/                   # BuildContext l10n helper
│  ├─ network/                # Dio factory, interceptors, failure mapper
│  ├─ observability/          # Firebase bootstrap, Crashlytics, Analytics
│  └─ status/                 # Server status cubit (cold-start banner)
├─ features/                  # Feature-first modules (data/domain/presentation)
│  ├─ auth/                   # Google + email-link sign-in (SignInCubit, EmailLinkCubit)
│  ├─ home/                   # Home screen (Phase 1 placeholder)
│  ├─ legal/                  # Terms, Privacy, and legal acceptance gate
│  ├─ onboarding/             # First-run intro slides
│  ├─ profile/                # Profile setup screen
│  └─ session/                # Backend session bootstrap & gates (SessionBloc)
└─ l10n/                      # app_en.arb + generated localizations (gen/)
```

## Adding strings (l10n)

1. Add keys to `lib/l10n/app_en.arb` using `feature_screen_element` naming with `@description` metadata.
2. Regenerate:

```bash
flutter gen-l10n
```

## Code generation

Run after editing `@freezed`, `@JsonSerializable`, or `@injectable` classes:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Or from the repo root: `melos run codegen`.

## Firebase & observability

- Android reads git-ignored `android/app/google-services.json` (never committed; decoded from `GOOGLE_SERVICES_JSON_BASE64` in CI).
- `initFirebase()` (`lib/core/observability/firebase_bootstrap.dart`) activates App Check (`AndroidDebugProvider` in debug, `AndroidPlayIntegrityProvider` in profile/release) and disables Crashlytics and Analytics collection in debug mode (`!kDebugMode`).
- **App Check debug token (debug builds only):** on first run, find the token in logcat by searching for `Firebase App Check debug token:`. Register it in Firebase Console → **App Check** → **Manage debug tokens** (one named token per developer device, ADR 0025). Never commit debug tokens.
- **Sideloaded release APKs:** App Check rejects them by default ("We couldn't verify this copy of the app"). In Firebase Console → **App Check** → **Apps** → `com.nearbae.app` → **Play Integrity**, register the SHA-256 of the certificate that signed the APK (without `android/key.properties` that is this machine's debug key) and, until the app is on Play, turn off the `PLAY_RECOGNIZED` requirement and require **device integrity**. Restore `PLAY_RECOGNIZED` before the public launch.

## Auth & onboarding flow (Phase 2)

- Sign-in supports **Google** (`google_sign_in` 7, lazily initialized with `GOOGLE_SERVER_CLIENT_ID`) and **passwordless email link** (Android App Link via `nearbae-in.firebaseapp.com/__/auth/links`; links-only Hosting deploy in `web/README.md`).
- When Firebase emits a signed-in user, `SessionBloc` calls `POST /v1/auth/session` with the Bearer ID token and `X-Firebase-AppCheck` (attached to the API origin only by `AuthInterceptor`, with one shared forced token refresh on `401 UNAUTHENTICATED`).
- `sessionRedirect` (`lib/app/router/session_redirect.dart`) gates navigation based on `SessionState` and `needsOnboarding`: legal acceptance (`GET /v1/legal/current` → `POST /v1/me/legal-acceptance`), then profile setup (`PATCH /v1/me`), then Home. Circle verification, location, and push registration arrive in later phases.

## Icons & splash

- **Launcher & notification icons** (from `brand/`, ADR 0018):
  `python apps/mobile/tool/gen_launcher_icons.py` (from repo root)
- **Native splash** (configured in `flutter_native_splash.yaml`):
  `dart run flutter_native_splash:create`

## Tests

```bash
flutter test
```

From the repo root: `melos run test` (includes local platform goldens) or `melos run test:ci` (CI goldens only).
