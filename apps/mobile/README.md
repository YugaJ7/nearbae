# Nearbae Mobile App

Flutter 3.50 app (`com.nearbae.app`) using `package:material_ui`, BLoC, and clean architecture. Single Firebase project (`nearbae-in`), no flavors (ADR 0014).

## Run locally

From `apps/mobile/`:

```bash
cp config/local.example.json config/local.json
# On a USB Android device, forward the local API port first:
adb reverse tcp:3000 tcp:3000
flutter run --dart-define-from-file=config/local.json
```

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
│  └─ home/                   # Phase 1 placeholder screen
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
- `initFirebase()` (`lib/core/observability/firebase_bootstrap.dart`) disables Crashlytics and Analytics collection in debug mode (`!kDebugMode`).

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
