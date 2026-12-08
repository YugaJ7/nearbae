# 0017. Generate the Dart API client with swagger_parser (freezed 4 + retrofit)

- **Status:** Accepted
- **Date:** 2026-12-08

## Context
SPEC §4.2 and §8.3 say `packages/api_client` is **generated** from `docs/api/openapi.yaml` and never edited by hand. Options:
- **openapi-generator `dart-dio`** v7.28.0: serialization is built_value or json_serializable only. **There is no freezed option.** It needs Java.
- **openapi_generator (pub) 7.0.0**: pins analyzer < 9 and build ≤ 5.0.0, which is **incompatible with freezed 4 / analyzer 14**.
- **swagger_parser 2.4.0** (Dart ^3.13): actively maintained. It supports OpenAPI 3.0, 3.1 and 3.2, **freezed ^4.0.3** / json_serializable / dart_mappable, and Retrofit + Dio clients.

## Decision
- Use **swagger_parser 2.4.x** with **freezed** models and a **Retrofit + Dio** client.
- `packages/api_client` holds only the generated output plus `swagger_parser.yaml`.
- Commands:
  - `melos run codegen:api` runs `dart run swagger_parser` then `build_runner`.
  - The pnpm alias `pnpm --filter server openapi:generate-client` (from SPEC §18) delegates to it.
- CI regenerates the client and fails on any diff (ADR 0016).

## Consequences
- The models match the app's freezed style. The repository layer maps them to domain entities.
- The OpenAPI spec must use generator-friendly patterns: named components, a `discriminator` on unions, and no inline anonymous enums.

## Alternatives considered
- openapi-generator dart-dio: built_value models clash with the freezed codebase.
- A hand-written retrofit client: violates the "generated, never hand-edited" rule.

## Sources
- https://pub.dev/packages/swagger_parser
- https://openapi-generator.tech/docs/generators/dart-dio/
- https://pub.dev/packages/openapi_generator
