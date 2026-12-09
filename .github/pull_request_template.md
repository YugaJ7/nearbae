## Summary

<!-- What changed and why? Link any relevant issue or ADR. -->

## Evidence

<!-- Before/after behaviour, screenshots (light/dark, 360px/1.3x), or test output. -->

## Merge danger

- **Door type:** <!-- Two-way (easily reversible) / One-way (migrations, breaking API, releases) -->
- **Blast radius:** <!-- Which packages, endpoints, or user flows are affected? -->

## Checklist (Definition of Done)

- [ ] Matches `design/<Screen>.png` at 390x844, or uses §9 tokens and is listed "awaiting design reference"
- [ ] Light + dark modes verified
- [ ] Skeleton, empty, error, offline, and server-waking states handled
- [ ] All user-facing text in ARB (`apps/mobile/lib/l10n/app_en.arb`)
- [ ] Motion tokens used; disabled under reduce-motion
- [ ] Accessibility: semantic labels, 48 px targets, contrast >= 4.5:1, no overflow at 1.3x text scale
- [ ] Tests: unit (domain + Bloc), widget (pages), golden (components, key screens), server unit + e2e per endpoint
- [ ] `melos run analyze`, `melos run test`, `pnpm -r lint`, `pnpm -r test` green with zero warnings
- [ ] Docs updated (README, OpenAPI, realtime events, ADRs)
