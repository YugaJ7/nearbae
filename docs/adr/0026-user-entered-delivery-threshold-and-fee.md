# 0026. Free-delivery threshold and fee are entered by the user

- **Status:** Accepted
- **Date:** 2026-12-09

## Context
- In Phase 0, each platform entry in `appConfig.platforms` was given a fixed `freeDeliveryThresholdInr` and `smallCartFeeInr`. The free-delivery hints were computed from those numbers.
- The human pointed out that these values are not fixed. The same platform may ask ₹99, ₹199 or ₹499 for free delivery depending on time, location and promotions. The fee also varies (₹30–50).
- Server-side constants would therefore show wrong hints and overstate the "fees saved" figures.

## Decision
1. **No per-platform numbers on the server.** `PlatformConfig` keeps only `id`, `label`, `androidPackage` and `enabled`.
2. **The user enters the threshold** on the intent sheet as an optional field, `intents.freeDeliveryThresholdInr` (₹1–2000). They copy it from what their delivery app shows right now. It can be edited and cleared with `null`.
   - The Nearby card shows **"₹X to free delivery"** as `freeDeliveryGapInr = threshold − cartValueInr`. It appears only when both numbers are set and the gap is greater than 0.
   - The incoming request shows **"₹X over free delivery"** as `overFreeDeliveryInr`. It uses the **receiver's** own threshold, and is null when the receiver set none.
   - When the group forms, `groups.freeDeliveryThresholdInr` is copied from the receiving (host-side) intent.
   - If the user leaves the threshold blank, these hints are simply hidden.
3. **The user enters the fee** on the intent sheet as an optional field, `intents.deliveryFeeInr` (₹0–200): the delivery or small-cart fee they would pay ordering alone.
   - When a member joins a group, it is snapshotted into `groups.members[].feeSavedInr`. If the member entered no fee, `appConfig.defaultFeeSavedInr` is used instead (env `DEFAULT_FEE_SAVED_INR`, default 30).
   - At close, every active member gets `stats.feesSavedInr += member.feeSavedInr`, and their `orderHistory.feeSavedInr` uses the same value.

## Consequences
- The contract changes before any client consumes it. `docs/api/openapi.yaml`, `docs/data-model.md`, `docs/realtime-events.md` and `docs/state-machines.md` are updated, and `packages/api_client` is regenerated.
- In Phase 1 the server's `/v1/app/config` stops returning thresholds and fees.
- In Phase 4, the intent DTOs, the Nearby projection and the request projection implement the optional fields, the gap calculation and its tests. The intent-sheet design needs two optional number inputs, which are not in the Figma yet; until then they use §9 tokens.
- Savings counters show the numbers users entered, so they are estimates. The UI copy should not claim more precision than that.
- This supersedes the "PLACEHOLDER" thresholds noted in the Phase 1 server skeleton.
