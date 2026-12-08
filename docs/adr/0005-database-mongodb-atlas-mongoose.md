# 0005. Database: MongoDB Atlas Free cluster (Mumbai) with Mongoose 9

- **Status:** Accepted (region to be confirmed by the human)
- **Date:** 2026-12-08

## Context
- SPEC §2 and §3: Atlas M0 in Mumbai, a ₹0 budget.
- Atlas has **renamed M0 to "Free cluster"**; the API size is still `M0`.
- Limits: 0.5 GB storage, 500 connections, 100 ops/s, 10 GB in and 10 GB out per rolling 7 days.
- Mumbai (AWS ap-south-1 / GCP asia-south1) is an Atlas region, but **free-tier availability there could not be verified**. A 2025 forum thread reports free-cluster creation hanging there.
- Mongoose is at **9.13.2** (Node ≥ 20.19) and @nestjs/mongoose at 12.0.2.

## Decision
- One Atlas **Free cluster**, preferring the **Mumbai** region. If the Atlas UI does not offer a free cluster in Mumbai, use the nearest free-eligible region (for example Singapore) and record it in a follow-up ADR.
- **Mongoose 9** through `@nestjs/mongoose` 12.
- TTL indexes on all temporary data, 2dsphere indexes for geo, and small documents. The size budget is in `docs/data-model.md`.
- Network access is `0.0.0.0/0` because Render has no static IP. This is compensated by a strong password, a least-privilege database user and TLS (SPEC §3).

## Consequences
- 100 ops/s caps throughput, which is fine for a pilot. The nearby queries must be index-backed.
- **Human action:** confirm in the Atlas UI that the region offers a free cluster.

## Alternatives considered
- Self-hosted Mongo: costs money and needs maintenance.
- Postgres on Render's free tier: it expires after 30 days.

## Sources
- https://www.mongodb.com/docs/atlas/reference/free-shared-limitations/
- https://registry.npmjs.org/mongoose
- https://registry.npmjs.org/@nestjs/mongoose
