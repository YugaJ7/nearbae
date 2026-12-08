# 0018. Package version baseline and pins (2026-12-08)

- **Status:** Accepted
- **Date:** 2026-12-08
- **Overrides:** SPEC §8.3 (package list: flutter_markdown, assumed majors)

## Context
SPEC §0.2 says to verify versions instead of assuming them. The research on 2026-12-08 found breaking majors and one dependency-resolution trap.

## Decision
**Flutter baseline** (use caret constraints from these versions):

| Area | Package versions |
|---|---|
| State | flutter_bloc 9.1.2, bloc_concurrency 0.3.2 (Dart ^3.14), hydrated_bloc 11.0.1 |
| Models | **freezed 4.0.3** (constructor params without `final`) with **freezed_annotation 3.1.0**; json_serializable 6.15.2 with json_annotation ≥ 4.12 < 4.13 |
| DI | get_it 9.3.0 (strict LIFO disposal), injectable 3.0.0, injectable_generator 3.1.4 |
| Routing | go_router 18.2.0, go_router_builder 4.5.4 |
| Network | dio 5.11.1, retrofit 4.10.0, retrofit_generator 10.3.3, connectivity_plus 7.3.2 |
| Realtime | **socket_io_client 3.1.6**, which pairs with socket.io server 4.8.x |
| Storage | flutter_secure_storage 11.2.0 (`storageNamespace`, compileSdk 37), drift 2.35.4, drift_dev 2.35.3 |
| Firebase | firebase_core 5.2.0, firebase_auth 7.1.0, firebase_messaging 17.1.0, firebase_crashlytics 6.1.0, firebase_analytics 13.1.0, **firebase_app_check 0.5.2**, google_sign_in 7.2.0 |
| Notifications, location, links | flutter_local_notifications 23.0.4, geolocator 14.2.0, permission_handler 13.1.1, url_launcher 6.3.3, app_links 7.2.2, share_plus 13.3.1 |
| UI | animations 3.0.0, flutter_animate 4.5.2, flutter_svg 2.5.1, widgetbook 3.25.0, **flutter_markdown_plus 1.0.12** |
| Utils | intl 0.20.3, **equatable 3.0.0** (`EquatableMixin` removed: use `with Equatable` or freezed) |
| Test | bloc_test 10.0.1, mocktail 1.0.5, alchemist 0.15.0 (material_ui), patrol 4.12.0 |
| Lints | very_good_analysis 11.1.0 |
| Assets | flutter_launcher_icons 0.14.4, flutter_native_splash 2.4.8 |
| Codegen | swagger_parser 2.4.x (ADR 0017) |

Pins and replacements:
- **build_runner is pinned to `2.17.0`**, because 2.17.1 requires `build` 5 and injectable_generator 3.1.4 requires `build ^4`. Remove the pin when injectable_generator supports build 5.
- **flutter_markdown is replaced by flutter_markdown_plus.** flutter_markdown is discontinued, and `replacedBy` on pub.dev points to flutter_markdown_plus.
- **Stale but kept:** flutter_animate (last release Nov 2024) and flutter_launcher_icons (June 2025). Re-evaluate in Phase 10. Fallbacks are the built-in implicit animations and manual adaptive-icon XML.

**Server baseline:**

| Area | Package versions |
|---|---|
| Nest | @nestjs/* 12.6.3, @nestjs/config 12.1.1, @nestjs/throttler 6.8.0, @nestjs/mongoose 12.0.2, @nestjs/swagger 12.1.3 |
| Data | mongoose 9.13.2 |
| Realtime | socket.io 4.8.4 |
| Validation | class-validator 0.15.1, class-transformer 0.5.1 |
| Security, logging | helmet 8.3.0, nestjs-pino 5.3.2, pino 10.4.0, pino-http 11.0.0 |
| Firebase | firebase-admin 14.5.1 |
| Test | jest 30.5.2 + ts-jest, supertest 7.3.2, mongodb-memory-server 11.4.0 |
| Tooling | **typescript 6.0.3 (exact)**, eslint 10.16.0, prettier 3.10.2 |

## Consequences
- Every version is checked again before its package is first added in a later phase (SPEC §0.2). If a major has changed, write a new ADR.
- Several plugins require compileSdk 37 (ADR 0002).

## Alternatives considered
- Leaving versions floating: the build_runner and injectable clash would break codegen at random.

## Sources
- https://pub.dev/api/packages/<name> (each package above, fetched 2026-12-08)
- https://pub.dev/packages/freezed/changelog
- https://pub.dev/packages/equatable/changelog
- https://pub.dev/packages/build_runner
- https://pub.dev/packages/injectable_generator
- https://pub.dev/packages/flutter_markdown
- https://pub.dev/packages/socket_io_client
- https://registry.npmjs.org/<name> (each package above)
