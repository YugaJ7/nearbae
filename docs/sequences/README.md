# Sequence Diagrams

End-to-end sequence diagrams for the Nearbae app, derived from [`docs/api/openapi.yaml`](../api/openapi.yaml), [`docs/realtime-events.md`](../realtime-events.md), [`docs/state-machines.md`](../state-machines.md), and [`docs/architecture.md`](../architecture.md).

| File | Flow | Key endpoints |
|---|---|---|
| [01-sign-in.md](01-sign-in.md) | Google & email-link sign-in, session bootstrap | `GET /v1/app/config`, `POST /v1/auth/session`, `GET /v1/legal/current`, `POST /v1/me/devices` |
| [02-onboarding.md](02-onboarding.md) | Legal acceptance, profile, circle verification, permissions | `POST /v1/me/legal-acceptance`, `PATCH /v1/me`, `POST /v1/circles/join-by-email`, `GET /v1/circle-invites/{code}`, `POST /v1/circles/{circleId}/join` |
| [03-intent-to-radar.md](03-intent-to-radar.md) | Post intent, cold-start retry, nearby query, live updates | `POST /v1/intents`, `GET /v1/nearby`, `PATCH /v1/intents/{intentId}`, `POST /v1/intents/{intentId}/renew`, `DELETE /v1/intents/{intentId}` |
| [04-request-lifecycle.md](04-request-lifecycle.md) | Send request, incoming push/socket, accept, decline, 60 s expiry | `POST /v1/requests`, `GET /v1/requests/{requestId}`, `POST /v1/requests/{requestId}/accept`, `POST /v1/requests/{requestId}/decline`, `POST /v1/requests/{requestId}/cancel` |
| [05-payment.md](05-payment.md) | UPI deep link / copy fallback, host confirm/reject, cash flow | `POST /v1/groups/{groupId}/members/me/payment`, `POST /v1/groups/{groupId}/members/{userId}/payment/confirm`, `POST /v1/groups/{groupId}/members/{userId}/payment/reject` |
| [06-order-to-rating.md](06-order-to-rating.md) | Order placed, delivery reminders, received, close, ratings, 48 h purge | `POST /v1/groups/{groupId}/order-placed`, `POST /v1/groups/{groupId}/received`, `POST /v1/groups/{groupId}/close`, `POST /v1/groups/{groupId}/ratings` |
| [07-order-run.md](07-order-run.md) | Create run, join, T−10 reminder, convert to group or cancel | `POST /v1/runs`, `POST /v1/runs/{runId}/join` |
| [08-block-report.md](08-block-report.md) | Block, report, auto-hide after 3 open reports, admin review | `POST /v1/blocks`, `POST /v1/reports`, `GET /v1/admin/reports`, `PATCH /v1/admin/reports/{reportId}`, `POST /v1/admin/users/{userId}/suspend` |
| [09-account-deletion.md](09-account-deletion.md) | In-app & web soft-delete, 7-day purge job | `DELETE /v1/me` |
