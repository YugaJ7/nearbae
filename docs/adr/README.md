# Architecture Decision Records

Format and rules: [0001](0001-record-architecture-decisions.md). **Where an ADR and `docs/SPEC.md` disagree, the ADR wins.**

| # | Title | Status | Overrides spec |
|---|---|---|---|
| [0001](0001-record-architecture-decisions.md) | Record architecture decisions | Accepted | — |
| [0002](0002-flutter-android-first-platform-targets.md) | Flutter, Android first: targetSdk 36, edge-to-edge, predictive back, 16 KB pages | Accepted | §2, §8.8 |
| [0003](0003-app-architecture-bloc-and-material-ui.md) | App architecture: bloc, clean architecture, atomic design_system, material_ui | Accepted | — |
| [0004](0004-backend-nestjs-node-typescript.md) | Backend: NestJS 12, Node 26 LTS, TypeScript 6.0.3 | Accepted | — |
| [0005](0005-database-mongodb-atlas-mongoose.md) | MongoDB Atlas Free cluster (Mumbai) + Mongoose 9 | Accepted (region to verify) | — |
| [0006](0006-realtime-socketio-fcm-fallback.md) | Realtime: Socket.IO server→client + FCM fallback | Accepted | — |
| [0007](0007-auth-google-and-email-link.md) | Auth: google_sign_in 7, email link on `nearbae-in.firebaseapp.com` | Accepted | §8.6 |
| [0008](0008-fcm-observability-app-check.md) | FCM, Crashlytics, Analytics, App Check (`providerAndroid`) | Accepted | — |
| [0009](0009-api-hosting-render-free.md) | Render free and the cold-start strategy | Accepted | — |
| [0010](0010-web-hosting-nearbae-in.md) | Firebase Hosting at `nearbae-in.web.app` | Accepted | §2, §6.3, §8.6, §15 |
| [0011](0011-payments-upi-and-cash.md) | UPI deep links + cash, no gateway | Accepted | — |
| [0012](0012-localization-gen-l10n.md) | gen-l10n, English only | Accepted | — |
| [0013](0013-theming-system-light-dark.md) | Theming: System / Light / Dark | Accepted | — |
| [0014](0014-single-firebase-project-no-flavors.md) | Single Firebase project, no flavors | Accepted | §2, §17, §18 |
| [0015](0015-monorepo-melos-pnpm-mit.md) | Melos 8 in root pubspec.yaml + pnpm 12, MIT | Accepted | §4.2 |
| [0016](0016-ci-github-actions.md) | CI: GitHub Actions | Accepted | — |
| [0017](0017-openapi-client-swagger-parser.md) | API client via swagger_parser (freezed + retrofit) | Accepted | — |
| [0018](0018-package-version-baseline.md) | Package version baseline and pins | Accepted | §8.3 |
| [0019](0019-product-rule-clarifications.md) | Product rule clarifications | Accepted | §13 |
| [0020](0020-group-retention-and-order-history.md) | Group 48 h purge + `orderHistory` | Accepted | §6.4 |
| [0021](0021-repo-workflow-and-antigravity-kit.md) | Human-owned commits; Antigravity kit private | Accepted | §0.2, §4.2 |
| [0022](0022-legal-domain-placeholders.md) | Legal domain change and placeholders (human edits) | Accepted | — |
| [0023](0023-group-closes-only-when-all-received.md) | An ordered group closes only when everyone has marked received (no host/timer close) | Accepted | §13 |
| [0024](0024-circle-verification-trust.md) | Circle verification: anyone creates circles (no approval), admin-only email domains, free-mail blocklist | Accepted | §1.5, §6.3 |
| [0025](0025-security-hardening.md) | Security hardening from the Phase 0 review | Accepted | §6.2, §13 |
| [0026](0026-user-entered-delivery-threshold-and-fee.md) | Free-delivery threshold and fee are entered by the user | Accepted | §12, §13, appConfig |
| [0027](0027-manual-releases.md) | Manual releases: a version button creates the tag and the GitHub Release | Accepted | — |
| [0028](0028-phase-2-auth-onboarding-decisions.md) | Phase 2: auth, legal and profile onboarding decisions | Accepted | §8.6, §12, §15; ADR 0022, 0025 |
| [0029](0029-phase-2-report-follow-ups.md) | Phase 2 report follow-ups | Accepted | §15; ADR 0025, 0028 |
| [0030](0030-phase-3-circles-location-decisions.md) | Phase 3: circles and location decisions | Accepted | §1.5, §6.3, §12; ADR 0024, 0028 |
| [0031](0031-v1-simplification-and-phase-4-decisions.md) | v1 simplification (no circles, no women-only) and Phase 4 decisions | Accepted | §1.3–§1.5, §12, §13; ADR 0019, 0020, 0023, 0024, 0030 |
| [0032](0032-phase-5-requests-match-push.md) | Phase 5: requests, match and push decisions | Accepted | §7, §13, §14; ADR 0025, 0031 |
| [0033](0033-cart-gap-matching-and-open-groups.md) | Cart + gap intents, same-platform best-fit list, open groups | Accepted | §7, §13; overrides ADR 0032 #1–#3, 0026 modes |
| [0034](0034-phase-6-group-order.md) | Phase 6 group order: items, payments, close-and-delete, ratings, timers | Accepted | §6.3, §6.5, §13; extends 0019 #7, 0020, 0023, 0031 #5, 0033 |
| [0035](0035-phase-8-notification-inbox.md) | Phase 8 notification inbox, settings, production indexes; order runs are v2 | Accepted | §14, §20; extends 0031 #1, 0032 |
| [0036](0036-phase-9-settings-safety.md) | Phase 9 settings, report and block, account deletion, admin endpoints | Accepted | §12, §13, §15, §20; overrides 0025 #6; extends 0025 #10, #12, 0034 #13 |
| [0037](0037-phase-10-polish-and-release.md) | Phase 10 polish, analytics, admin tool and release preparation | Accepted | §9.6, §11, §15, §19, §20; extends 0025 #3, 0027, 0036 #8, #16 |

## Open verifications (human)
- Atlas: is a Free cluster offered in Mumbai? (0005)
- Render: is Docker allowed on the free plan? There is a native-runtime fallback. (0009)
- Does Firebase serve `assetlinks.json` automatically on `nearbae-in.firebaseapp.com`? (0007)
- ~~Spark plan and extra Hosting sites~~ resolved: the project ID is `nearbae-in`, so `nearbae-in.web.app` is the default site and no extra site is needed. (0010)
