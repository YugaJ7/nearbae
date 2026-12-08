# 0002. Flutter, Android first: SDK levels, edge-to-edge, predictive back, 16 KB pages

- **Status:** Accepted
- **Date:** 2026-12-08
- **Overrides:** SPEC §2 (targetSdk "verify"), §8.8 (status/navigation bar colours)

## Context
- Flutter stable is **3.50.2 with Dart 3.14.2**. The local machine has 3.50.1 / 3.14.0.
- Google Play has required **targetSdk 36** for new apps and updates since 31 Aug 2026; the extension ended 1 Nov 2026.
- On Android 15+ with targetSdk ≥ 35, `setStatusBarColor` has no effect.
- `setNavigationBarColor` has no effect with gesture navigation, and is forced to 80 % alpha with 3-button navigation.
- With targetSdk 36 on Android 16, the edge-to-edge opt-out is disabled and predictive back is on by default: `onBackPressed` / `KEYCODE_BACK` are not delivered.
- From **1 Feb 2027**, app updates that do not support 16 KB memory pages are rejected.
- Flutter 3.50 needs AGP ≥ 9.1.1, Gradle ≥ 9.3.1 and Java 17. AGP 10 is blocked.
- Several plugins need **compileSdk 37**: flutter_local_notifications 23, permission_handler 13, flutter_secure_storage 11.
- With targetSdk 36, Android 16 ignores orientation and aspect-ratio locks on screens of sw600dp or wider.

## Decision
- Flutter **3.50.x** stable and Dart **3.14.x**. Android first; the code stays iOS-compatible (iOS 15+ later).
- `minSdk 31`, **`targetSdk 36`**, **`compileSdk 37`**. AGP and Gradle at or above the Flutter 3.50 floor; Java 17.
- **Edge-to-edge always.** Screens paint behind the system bars and handle insets with `SafeArea` / `MediaQuery.paddingOf`. We set **only the icon brightness** of the system bars from the theme, through `AnnotatedRegion<SystemUiOverlayStyle>`. This replaces §8.8 "status bar/navigation bar colors follow the theme".
- **Predictive back:** use `PopScope` only. No `WillPopScope`, no `onBackPressed`.
- **16 KB pages:** release CI checks the AAB/APK with `zipalign -c -P 16` (or the APK Analyzer), and native plugin `.so` files must be 16 KB aligned.
- Layouts must not depend on locked orientation (this matches SPEC §9.7, landscape scrolls).

## Consequences
- The bottom navigation and sheets must pad for the gesture area. Goldens must include insets.
- Upgrade Flutter locally to 3.50.2 (human action).
- New Play requirements (API 37) will force another ADR.

## Alternatives considered
- targetSdk 35 with the edge-to-edge opt-out: Play rejects it.
- Coloured system bars through native styles: they have no effect on Android 15+.

## Sources
- https://support.google.com/googleplay/android-developer/answer/11926878
- https://developer.android.com/google/play/requirements/target-sdk
- https://developer.android.com/about/versions/15/behavior-changes-15
- https://developer.android.com/about/versions/16/behavior-changes-16
- https://developer.android.com/guide/practices/page-sizes
- https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json
- docs.flutter.dev/release/breaking-changes/android-build-tool-minimum-versions
