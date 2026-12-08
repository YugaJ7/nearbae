---
description: Run the Nearbae Definition of Done (spec §0.3) on the current feature
argument-hint: <feature name, e.g. nearby>
---

Check the feature **$ARGUMENTS** against the Definition of Done in `docs/SPEC.md` §0.3, as amended by the ADRs. For every item, give evidence: a command output, `file:line` or a golden path. Mark each ✅ / ❌ / N/A.

1. **Design:** the screen matches `design/<Screen>.png` at 390×844 (look it up in `docs/design-map.md`), or it is listed as "awaiting design reference" and uses §9 tokens exactly. Run the `design-fidelity-checker` agent.
2. **Themes:** light and dark goldens exist and are correct.
3. **States:** skeleton loading, empty, error, offline and server-waking (Render cold start) are each reachable, and each has a widget test.
4. **Strings:** all strings are in `apps/mobile/lib/l10n/app_en.arb` with `@description`. Run `grep -rnE "Text\(\s*['\"]" apps/mobile/lib/features`; the expected result is no matches.
5. **Motion:** motion uses motion tokens and is disabled when `MediaQuery.disableAnimationsOf` is true.
6. **Accessibility:** semantic labels, tap targets ≥ 48 px, contrast ≥ 4.5:1, no overflow at 1.3× text scale and 360 px width (goldens at 360×800, 390×844 and 412×915).
7. **Tests:**
   - unit tests for domain + Bloc;
   - widget tests for pages;
   - alchemist goldens for new design-system components and key screens;
   - server unit + e2e tests for every endpoint touched, covering each §13 rule (run the `spec-guardian` agent).
8. **Zero warnings:** `melos run analyze`, `melos run test`, `pnpm -r lint` and `pnpm -r test` all pass.
9. **Docs:** README, `docs/api/openapi.yaml`, `docs/realtime-events.md` and the ADRs are updated.
10. **Project rules:** the project `flutter-reviewer` agent returns APPROVE (tokens only, material_ui imports, edge-to-edge, `PopScope`, ARB-only).

Output: the checklist table, then "**DoD: PASS**" or "**DoD: FAIL**" with the blocking items. Do not commit anything.
