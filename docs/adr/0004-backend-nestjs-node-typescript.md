# 0004. Backend: NestJS 12 on Node 26 LTS, TypeScript pinned to 6.0.3

- **Status:** Accepted
- **Date:** 2026-12-08

## Context
- SPEC §2: Node.js current LTS + NestJS + strict TypeScript.
- **Node 26 has been Active LTS since 2026-10-28**, at 26.14.0; the local machine has 26.5.0. Node 26 **no longer bundles Corepack**.
- NestJS is at **12.6.3**.
- The npm `latest` tag for TypeScript is **7.0.2** (the native port), but `@nestjs/swagger` 12 accepts TS `^5.5 || ^6` and `ts-jest` needs TS < 7.
- nestjs-pino 5.3.2 needs Node ≥ 22.12, and firebase-admin 14 needs Node ≥ 22.

## Decision
- Runtime **Node 26 LTS** (`engines.node: ">=26.0.0"`, `.nvmrc` = `26`). The Docker base image is `node:26-alpine` (or `-slim`).
- **NestJS 12.x** with `@nestjs/config`, `@nestjs/throttler` 6.x (in memory), helmet 8, class-validator 0.15 / class-transformer 0.5.1, and nestjs-pino 5 with pino 10.
- **TypeScript pinned to exactly `6.0.3`**, with `strict: true` and no `any` (ESLint 10 flat config + Prettier 3).
- pnpm 12 is installed directly (`npm i -g pnpm`) or through userland Corepack (`npm i -g corepack`). `packageManager` is pinned in the root `package.json`.
- Tests: jest 30 + ts-jest, supertest 7, mongodb-memory-server 11.

## Consequences
- TS 7 is blocked until the swagger and ts-jest peers allow it. Re-evaluate quarterly.
- Dependabot ignores TypeScript majors (2026-12-24): PR #19 had merged TS 7.1.2, which broke lint
  (typescript-eslint) and `nest build`, so CI and the Render deploys failed. Remove the ignore when TS 7 is supported.
- class-transformer has been unmaintained since 2021 but is still Nest's peer. Accepted.

## Alternatives considered
- Node 24 (Maintenance LTS): older, with no benefit.
- TS 7: breaks the peer ranges.
- Express without Nest: rejected by SPEC §2.

## Sources
- https://nodejs.org/en/about/previous-releases
- https://nodejs.org/dist/index.json
- https://registry.npmjs.org/@nestjs/core
- https://registry.npmjs.org/typescript
- https://registry.npmjs.org/@nestjs/swagger
- https://registry.npmjs.org/ts-jest
- https://registry.npmjs.org/nestjs-pino
