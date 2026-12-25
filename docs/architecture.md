# Nearbae — Architecture

Status: **Phase 0 draft, awaiting review**. Source of truth: `docs/SPEC.md`. Where an ADR disagrees with the spec, the ADR wins (see `docs/adr/README.md`).

Companion documents:
- [data-model.md](data-model.md)
- [state-machines.md](state-machines.md)
- [realtime-events.md](realtime-events.md)
- [api/openapi.yaml](api/openapi.yaml)
- [threat-model.md](threat-model.md)
- [sequences/](sequences/)

**Fixed facts (ADR 0010, 0014):**
- One Firebase project, **`nearbae-in`**. There are no flavors, only the Flutter build modes debug, profile and release.
- The web site is **https://nearbae-in.web.app**.
- Email sign-in links are served from **nearbae-in.firebaseapp.com**.
- Both domains serve the same Hosting site, so one `/.well-known/assetlinks.json` covers both.

---

## 1. Component view

```mermaid
flowchart LR
  subgraph Phone["Android phone (Flutter app · com.nearbae.app)"]
    direction TB
    UI["presentation<br/>pages · blocs/cubits<br/>design_system (atoms→templates)"]
    DOM["domain<br/>entities · use cases · repo contracts"]
    DATA["data<br/>repositories · DTO mapping"]
    subgraph CORE["core"]
      DIO["Dio + interceptors<br/>(auth · App Check · retry · request-id)"]
      SOCK["socket_io_client<br/>(WebSocket only)"]
      DRIFT["drift DB<br/>cache + chat outbox"]
      SEC["flutter_secure_storage"]
      FCMC["firebase_messaging<br/>+ local notifications"]
      GLOBAL["Global state: SessionBloc · ThemeCubit ·<br/>ConnectivityCubit · ServerStatusCubit<br/>(auth feature: SignInCubit · EmailLinkCubit)"]
    end
    UI --> DOM --> DATA --> CORE
  end

  subgraph Render["Render free web service (Docker · Node 26 · NestJS 12)"]
    direction TB
    GW["HTTP /v1 controllers<br/>+ Socket.IO gateway /v1"]
    XC["Cross-cutting: AuthGuard (firebase-admin) · AppCheckGuard ·<br/>ValidationPipe · Throttler · ErrorFilter · pino"]
    MODS["Modules: auth · users · circles · intents · nearby · requests ·<br/>groups · runs · ratings · safety · notifications · legal ·<br/>jobs · realtime · admin · health · dev*"]
    SCHED["Job scheduler<br/>(in-process, Mongo-backed)"]
    GW --> XC --> MODS
    MODS <--> SCHED
  end

  subgraph Atlas["MongoDB Atlas Free cluster (Mumbai, 512 MB)"]
    DB[("users · circles · memberships · intents · requests ·<br/>groups · messages · runs · ratings · blocks · reports ·<br/>notifications · deviceTokens · jobs · orderHistory · appConfig")]
  end

  subgraph Firebase["Firebase project nearbae-in"]
    AUTH["Auth<br/>Google + email link"]
    FCM["Cloud Messaging"]
    AC["App Check<br/>(Play Integrity)"]
    HOST["Hosting<br/>nearbae-in.web.app<br/>nearbae-in.firebaseapp.com"]
    CRASH["Crashlytics"]
    ANA["Analytics"]
  end

  CRON["cron-job.org<br/>GET /health every 10 min"]

  DIO -- "HTTPS REST /v1<br/>Bearer ID token + X-Firebase-AppCheck" --> GW
  SOCK -- "WSS /v1 (server→client only)" --> GW
  MODS -- "Mongoose (TLS, SRV)" --> DB
  MODS -- "verifyIdToken · verifyToken (App Check) ·<br/>send (FCM)" --> Firebase
  FCM -- push --> FCMC
  Phone -- "sign-in · ID tokens" --> AUTH
  Phone -- "App Check token" --> AC
  Phone -- "crashes · events (no PII)" --> CRASH & ANA
  Phone -- "App Links: /__/auth/links · /join/CODE" --> HOST
  CRON --> GW
```

`dev*`: the dev module is mounted only when `ENABLE_DEV_ROUTES=true`, and its routes also require the `admin` claim plus `ADMIN_UIDS` (staff admins only; there are no circle admins in v1). **Fail closed (ADR 0025):** the server refuses to boot if `ENABLE_DEV_ROUTES=true` or `APP_CHECK_ENFORCE=false` while `NODE_ENV` is not `development`/`test`, or while the `RENDER` env var is set (Render sets it on every service, so this holds even if `NODE_ENV` is forgotten). Circles (`circles`, `runs`) are switched off in v1 (`CIRCLES_ENABLED=false`) and planned for v2.

### 1.1 Responsibilities

| Component | Owns | Never does |
|---|---|---|
| Flutter app | UI and state, local cache, chat outbox, deep links, UPI intent launch | It holds no business rules that the server doesn't enforce, and never sends a mutation over the socket. |
| NestJS API | All business rules (spec §13, ADR 0019), persistence, job timers, fan-out to Socket.IO and FCM | It never stores coordinates beyond the intent TTL, never holds money and never logs tokens or locations. |
| Atlas | Durable state; TTL backups for temporary data | Files and blobs. |
| Firebase Auth | Identity (Google, email link). Sends the sign-in emails. | Authorization: the API checks status, roles and the `admin` claim. |
| FCM | Delivers events when the socket is down or the app is backgrounded | It is not the source of truth; the app always refetches. |
| Firebase Hosting | Legal pages, `/delete-account`, `/join/CODE` (unused in v1; v2), the email-link landing, `assetlinks.json` | Dynamic content: the web forms call the API. |
| cron-job.org | Keeps the Render instance warm | — |

### 1.2 App layering (spec §8, ADR 0003)

```mermaid
flowchart TB
  P["presentation (feature)<br/>Page → BlocBuilder/Listener → Bloc (freezed events/states)"]
  D["domain (feature)<br/>UseCase → Repository contract → Entity"]
  R["data (feature)<br/>RepositoryImpl → RemoteDataSource (generated api_client) · LocalDataSource (drift) · RealtimeSource (socket stream)"]
  C["core<br/>DI (get_it/injectable) · network · socket · storage · errors (Result&lt;T, AppFailure&gt;) · l10n · connectivity · permissions"]
  DS["packages/design_system<br/>tokens · atoms · molecules · organisms · templates"]
  API["packages/api_client<br/>GENERATED from docs/api/openapi.yaml (swagger_parser, ADR 0017)"]
  P --> D
  R --> D
  R --> C
  R --> API
  P --> DS
```

Dependencies point inward. Domain imports nothing from Flutter, Dio or drift. Feature pages compose only design_system components, with no raw colours, text styles, paddings or radii.

---

## 2. Request flow (REST)

```mermaid
sequenceDiagram
  autonumber
  participant B as Bloc
  participant Repo as Repository
  participant Dio as Dio interceptors
  participant FA as Firebase SDK
  participant API as NestJS /v1
  participant G as Guards/Pipes
  participant S as Service
  participant M as MongoDB

  B->>Repo: useCase(params)
  Repo->>Dio: call generated client
  Dio->>FA: getIdToken() (cached; refreshes near expiry) + App Check getToken()
  Dio->>API: HTTPS + Authorization: Bearer · X-Firebase-AppCheck · X-Request-Id
  API->>G: helmet → body limit → pino (req id) → IP throttle (trust proxy = 1)
  G->>G: AuthGuard: verifyIdToken (checkRevoked on session/admin/dev/DELETE me) → users by firebaseUid → status active?
  G->>G: AdminGuard (admin routes): claim admin AND uid in ADMIN_UIDS
  G->>G: User throttle (per user, after auth)
  G->>G: AppCheckGuard: verifyToken (always enforced in production; consume on request/payment/report)
  G->>G: ValidationPipe (whitelist, forbidNonWhitelisted)
  G->>S: handler
  S->>M: guarded findOneAndUpdate / query
  M-->>S: doc or null (guard failed)
  S-->>API: DTO or DomainError(code)
  API-->>Dio: 2xx JSON or { error: { code, message, details } }
  Dio-->>Repo: Response / DioException
  Repo-->>B: Result<T, AppFailure>
  B->>B: map failure.code → ARB message → state
```

**Interceptor chain (app, in order — `lib/core/network/dio_factory.dart`):**

| # | Interceptor | Behaviour |
|---|---|---|
| 1 | `RequestHeadersInterceptor` | Adds `X-App-Version` and a random `X-Request-Id` (32 hex chars) unless the caller set one. |
| 2 | `AuthInterceptor` | Strips auth headers first, then attaches `Authorization: Bearer <ID token>` and `X-Firebase-AppCheck` **to the API origin only**. On `401 UNAUTHENTICATED` (when not already replayed and body is not `FormData`/`Stream`), performs **one** forced ID token refresh (shared across concurrent 401s) and replays the request. |
| 3 | `ServerStatusInterceptor` | Reports slow/unreachable responses to `ServerStatusCubit`. |
| 4 | `RetryInterceptor` | Retries connection errors, timeouts and 502/503/504 with backoff 1, 2, 4, 8, 16 s for up to 60 s (Render cold start). Only GET/HEAD/OPTIONS or requests with an `Idempotency-Key`; 4xx never. |

No logging interceptor is installed (tokens and PII must never be logged).

**Server cross-cutting (spec §6.2):**
- **Error format:** `{ "error": { "code", "message", "details" } }`. Codes are stable and listed in OpenAPI `ErrorCode`.
- **Errors in practice:**
  - Domain errors map to 4xx.
  - Unknown errors map to a 500 `INTERNAL_ERROR`, with no stack trace in the response.
  - `426 UPDATE_REQUIRED` is returned when `X-App-Version` is below `appConfig.minSupportedVersion`.
- **Throttling (ADR 0025):** `@nestjs/throttler` in memory, in two layers.
  - **Per IP, before authentication.** Express `app.set('trust proxy', 1)` so the client IP comes from Render's single proxy hop (not spoofable via extra `X-Forwarded-For` entries). Limits are generous enough for hostel/campus NAT.
  - **Per user, after authentication** (keyed by user id).
  - Named limits: invite-code attempts (10 failures per user per hour, shared by join and preview → `INVITE_ATTEMPTS_LOCKED`); the socket handshake has its own IP limit (60/min) before token verification (realtime-events §2.2).
  - Business limits (3 pending requests, 20 requests per hour) are enforced in services as domain errors, not by the throttler.
- **Idempotency:** `Idempotency-Key` replies are stored in `idempotencyKeys`, scoped per user and route, for 24 h.
- **Group access:** non-members (including members who left) get `404 NOT_FOUND`, never 403, so a group's existence is not revealed.

---

## 3. Authentication flow (ADR 0007)

```mermaid
flowchart TD
  Start([App start]) --> Signed{Firebase user cached?}
  Signed -- yes --> Session
  Signed -- no --> SignIn[Sign in screen]
  SignIn --> G[Continue with Google]
  SignIn --> E[Continue with email]
  G --> GI["GoogleSignIn.instance.initialize(serverClientId) lazily on first sign-in<br/>authenticate() → idToken"]
  GI --> GC["GoogleAuthProvider.credential(idToken) → signInWithCredential"]
  E --> EM["Enter email → sendSignInLinkToEmail(ActionCodeSettings:<br/>url=https://nearbae-in.web.app/auth/email-link, handleCodeInApp=true,<br/>androidPackageName=com.nearbae.app; linkDomain omitted)"]
  EM --> Store["Store pending email (secure storage)"] --> Check["Check your email<br/>(Open mail app · resend after 30 s)"]
  Check --> Link["User taps link → https://nearbae-in.firebaseapp.com/__/auth/links…<br/>Android App Link (autoVerify) opens the app"]
  Link --> Valid{isSignInWithEmailLink?}
  Valid -- no/expired --> Expired[Link expired / invalid screen]
  Valid -- yes --> HasEmail{pending email on device?}
  HasEmail -- no --> Ask[Ask for email again] --> SL
  HasEmail -- yes --> SL[signInWithEmailLink]
  GC --> Session
  SL --> Session
  Session["POST /v1/auth/session (Bearer ID token)<br/>creates user on first login · returns profile + needsOnboarding flags"]
  Session --> Flags{needs…?}
  Flags -- legal --> Legal[Age 18+ + Terms/Privacy acceptance]
  Flags -- profile --> Profile[Profile setup]
  Flags -- location --> Loc["Set location (device-only, 4 dp)"]
  Flags -- none --> Home([Home])
  Legal --> Profile --> Loc --> Home
```

**Client state & redirect rules (Phase 2–4):**
- **Auth cubits (`features/auth`):** `SignInCubit` drives Google sign-in; `EmailLinkCubit` handles incoming email links (reading pending email from `PendingEmailCubit` or emitting `EmailLinkNeedsEmail` on another device).
- **Phase 3–4 features:**
  - `features/circles` *(v2, switched off in v1 via `circlesEnabled=false`)*: `CircleSearchBloc`, `JoinCircleCubit`, `RequestCircleCubit`, `InviteCubit`, `PendingInviteCubit` (persists `/join/CODE` links), and `CircleOnboardingCubit`.
  - `features/location`: `LocationCubit`, `SetLocationPage`, `LocationOffView`, and local `SavedLocation` (4 dp + landmark, device-only, ADR 0030 #1).
  - `features/settings`: `SettingsRepository` (`PUT /v1/me/settings` for notification and theme preferences).
- **`SessionBloc` states (`features/session`):** `SessionUnknown` → `SessionSignedOut` | `SessionStarting` → `SessionReady(user, onboarding, isSubmitting, actionFailure)` | `SessionFailed(failure)`. Backend errors `UNAUTHENTICATED`, `ACCOUNT_SUSPENDED`, `ACCOUNT_DELETED`, `EMAIL_NOT_VERIFIED`, and `FORBIDDEN` trigger Firebase sign-out while keeping `SessionFailed` visible.
- **Onboarding order (ADR 0031 #1):** legal → profile → location → home. (The circle step is hidden in v1 while `circlesEnabled=false`.)
- **Redirect rules (`sessionRedirect`):**
  - `SessionUnknown` → `/splash`.
  - `SessionSignedOut` / `SessionFailed` / `SessionStarting` → stay on public routes (splash, onboarding, sign-in, email entry, check email, link confirm/invalid, legal terms/privacy); otherwise → `/sign-in`.
  - `SessionReady` with `needsLegal` → legal gate (`/legal/accept`, `/legal/terms`, `/legal/privacy`).
  - `SessionReady` with `needsProfile` → `/profile/setup`.
  - `SessionReady` (gates cleared) → location (device-only, rounded to 4 dp) → home (`/`). (Circle onboarding and the Home "Join a circle" prompt are hidden in v1 while `circlesEnabled=false`.) Legal Terms/Privacy stay readable.

**Details:**
- The server **never** trusts client claims. It reads `email`, `email_verified`, `firebase.sign_in_provider` and the custom claim `admin` from the verified token. The `admin` claim counts only if the UID is also in the server env `ADMIN_UIDS` (ADR 0025).
- `POST /v1/auth/session`, admin and dev routes, `DELETE /v1/me` and the socket handshake use `verifyIdToken(token, checkRevoked = true)`, so a revoked session or a deleted Firebase user stops working at once on those paths. Other routes rely on the 1 h token lifetime plus the `users.status` check.
- `POST /v1/auth/session` never recreates a profile for a UID whose user is `deleted` or `suspended`, and rejects sign-ins matching an `accountTombstones` row (UID or SHA-256 of the email; accounts suspended, hidden by reports or with an upheld report, 1 year; ADR 0037), so a suspended user cannot delete and re-register.
- `emailDomain` *(v2, switched off in v1 when `CIRCLES_ENABLED=false`)*: in v1 `POST /v1/auth/session` skips email-domain auto-join; in v2 it is used only when `email_verified` is true, only for domains a **staff admin** has set on a circle (exact match), and never for public webmail domains (`FREE_MAIL_DOMAINS`; ADR 0024).
- Re-acceptance:
  - `GET /v1/legal/current` is compared with `users.legal.*Version` at every session start.
  - If they differ, the app shows the "Re-accept on version change" screen.
  - The API returns `LEGAL_ACCEPTANCE_REQUIRED` for protected mutations until the user accepts.
- **Suspension and deletion:**
  - The AuthGuard rejects the request.
  - The realtime gateway emits `session.revoked` and disconnects.
  - The app shows the suspended state, or signs the user out.
- **Sign-out:** `DELETE /v1/me/devices/:token`, clear drift and secure storage, then Firebase `signOut()` and `GoogleSignIn.instance.signOut()`.

---

## 4. Realtime and FCM fallback (ADR 0006, realtime-events.md)

```mermaid
flowchart LR
  REST["REST mutation<br/>(the only way to change state)"] --> SVC["Service applies a guarded update<br/>(group: $inc version)"]
  SVC --> EVT["Domain event (one eventId, UUID v7)"]
  EVT --> SIO{"Recipient has a live socket<br/>in room user:/group:?"}
  SIO -- yes --> EMIT["Socket.IO emit"]
  EVT --> PUSHQ{"Event has an FCM fallback<br/>(realtime-events §3)<br/>and category enabled?"}
  PUSHQ -- yes --> FCMS["FCM send (data.eventId, data.route)"]
  EVT --> INBOX["notifications insert<br/>→ notification.created"]
  EMIT --> APP["App: dedupe LRU by eventId<br/>apply (version rule) or refetch"]
  FCMS --> APP
```

**Rules:**
1. **Mutations go only over REST.** The socket is server→client only, and clients cannot join rooms.
2. **Group versioning:** `version == local + 1` → apply; `≤ local` → ignore; `> local + 1` → refetch `GET /v1/groups/{id}`.
3. **Resync on every (re)connect.** Refetch the live intent, nearby (if the screen is open), pending requests, the active group and its newest messages, then **flush the outbox**, then the inbox badge. Refetches are debounced to at most once per 5 s per resource.
4. **Lifecycle:**
   - The socket is connected only while the app is in the foreground. It disconnects 10 s after the app goes to the background.
   - While the app is backgrounded, FCM is the delivery path.
   - Messages are pushed only to members without a live socket.
5. **Token expiry:** the server emits `session.revoked {token_expired}` at the token's `exp`. The client reconnects proactively about 5 minutes before `exp`.

---

## 5. Cold start (Render free, ADR 0009)

```mermaid
sequenceDiagram
  autonumber
  participant App
  participant SSC as ServerStatusCubit
  participant R as Render edge
  participant API as NestJS
  App->>R: first request (e.g. POST /v1/auth/session)
  Note over R: instance asleep (>15 min idle) → boot ≈ 30–60 s
  App->>SSC: request pending > 2 s
  SSC-->>App: state = waking → non-blocking banner "Connecting to Nearbae…" + skeletons
  R-->>App: 502/503 or timeout
  App->>App: Retry interceptor: backoff 1·2·4·8·16·29 s (≈60 s)
  R->>API: boot → Mongo connect → reschedule jobs → listen
  App->>API: retry succeeds
  API-->>App: 200
  App->>SSC: success → state = online (banner hides)
  Note over App,SSC: after ≈60 s with no success → state = unreachable → "Server waking / error" state with Retry
```

- `GET /health`: no auth, **no DB access**, and a response in under 50 ms. It returns `{status:"ok", version, uptimeS}`. An admin-only variant reports `dbStats.storageSize` (alert above 300 MB, data-model §4).
- **cron-job.org** pings `/health` every 10 minutes, so the instance rarely sleeps. A foreground socket also keeps it awake.
- **Boot order:** config validation (fail fast) → Mongo connect → `appConfig` seed-if-missing → index sync (non-prod) → **job recovery** (§6) → HTTP + Socket.IO listen.
- Redeploys and restarts drop every socket. Clients reconnect with backoff (1 s up to a 30 s max, with jitter) and resync (§4).

---

## 6. Jobs scheduler

```mermaid
flowchart TD
  Boot([Boot]) --> Recover["UPDATE jobs SET status=pending<br/>WHERE status=running AND lockedUntil < now"]
  Recover --> Loop
  Loop["Every ≤ 5 s (and on schedule() for runAt ≤ now+5 s)"] --> Claim["findOneAndUpdate<br/>{status:pending, runAt ≤ now} sort runAt<br/>→ status=running, lockedUntil=now+60 s, lockedBy=instanceId, attempts+1"]
  Claim -- none --> Loop
  Claim -- job --> Run["Handler re-checks its guard on current state<br/>(e.g. request still pending?)"]
  Run -- guard false --> Done[status=done no-op]
  Run -- ok --> Effects["Apply guarded update + emit events/FCM"] --> Done
  Run -- error --> Retry{"attempts < maxAttempts (5)?"}
  Retry -- yes --> Back["status=pending, runAt=now+backoff(attempts), lastError"]
  Retry -- no --> Failed["status=failed (log error, alert in admin)"]
  Done --> Loop
  Back --> Loop
```

- **Persisted:** every timer is a `jobs` document with a unique `dedupeKey`. Scheduling the same timer twice is a no-op, and a renewal makes a new key because the key includes `expiresAt`.
- **Lease:** 60 s. Long handlers extend `lockedUntil`. One instance is expected, but the lease keeps it safe if Render overlaps instances during a deploy.
- **Idempotency:** every handler re-checks its state guard. Emitted events carry a stable `eventId` derived from the job's `dedupeKey`, so a re-run does not create duplicate pushes, and the client dedupes.
- **After sleep:** overdue jobs run in `runAt` order on wake. User-visible effects are still correct because the guards check *current* state. For example, an expired request is expired even if the job ran 40 s late, because API reads also filter on `expiresAt > now`.
- **Cleanup:** TTL on `jobs.completedAt` after 7 days. The catalogue is in [state-machines.md §7](state-machines.md).

---

## 7. Offline and local data (spec §8.5)

| Store | Contents | Rules |
|---|---|---|
| `flutter_secure_storage` | the pending email-link address, the device FCM token cache, App Check debug flag (debug only) | Firebase manages its own tokens. We never store ID tokens ourselves. |
| drift `cache_*` tables | last-known `me` profile, Home summary, active group snapshot + latest message page, upcoming runs | Shown instantly at start, then refreshed. A group snapshot is replaced only by a newer `version`. Wiped on sign-out and on account deletion. |
| drift `outbox` | chat messages `{clientMessageId (UUID v7), groupId, body, createdAt, state: pending/failed}` | A message appears instantly with a pending tick. It is sent **sequentially** (`bloc_concurrency.sequential`) when online and after resync. The server dedupes with the unique `(groupId, clientMessageId)` index. If the group is closed or the user left, the message is marked failed with "Couldn't send". |
| hydrated_bloc | `ThemeCubit` (System/Light/Dark), onboarding-seen flag | — |

`ConnectivityCubit` (connectivity_plus plus a real reachability probe on `/health`) drives the **Offline** state. Server slowness is shown by `ServerStatusCubit` instead. The two are kept separate so that "no internet" and "server waking" display differently.

---

## 8. Failure modes

| # | Failure | Detection | What the user sees (spec §12 state) | Recovery |
|---|---|---|---|---|
| 1 | No internet | `ConnectivityCubit` (no network or probe fails) | **Offline** banner. Cached Home, group and chat shown; actions disabled except chat compose (outbox) | Automatic when back online: resync, flush outbox |
| 2 | Render asleep / cold start | First request takes more than 2 s, or 502/503/timeout | **Server waking** banner ("Connecting to Nearbae…") plus skeletons | Retry interceptor (≈60 s); then the **Error** state with Retry |
| 3 | API 5xx / bug | 500 `INTERNAL_ERROR` | **Error** state (`StateScreen`) or toast for inline actions; Crashlytics non-fatal with request ID | Retry button; idempotent retry |
| 4 | Atlas unreachable / storage full | Server: Mongo errors → 503 `SERVICE_UNAVAILABLE`; admin `/health` alert above 300 MB | Same as #2/#3 | Human: Atlas dashboard; purge, or apply data-model §4 mitigations |
| 5 | Socket dropped (deploy, sleep, network) | `disconnect` / `connect_error` | Nothing at first; after 5 s the **Server waking** banner if REST also fails | Socket backoff reconnect, then resync; FCM covers the meantime |
| 6 | FCM not delivered (Doze, token stale) | Not detectable on the client; FCM `UNREGISTERED` on the server | Missed push; state corrected on the next open via resync | Server deletes the stale token; app re-registers its token on every start |
| 7 | ID token expired / revoked | 401 `UNAUTHENTICATED`; `session.revoked` | Silent refresh; if that fails, the **Sign in** screen | Force refresh once, then sign out |
| 8 | Account suspended / deleted | 403 `ACCOUNT_SUSPENDED` / `ACCOUNT_DELETED`; `session.revoked {suspended}` | Suspended screen (Help & safety link) / signed out | Contact grievance email |
| 9 | App Check failure | 401 `APP_CHECK_FAILED` (enforced) | After 3 retries: "device not supported / update the app" state | Update from Play; debug devices register a debug token |
| 10 | App below minimum version | 426 `UPDATE_REQUIRED` or `GET /v1/app/config` | **Update required** screen (blocking) | Open Play Store |
| 11 | Legal version changed | `LEGAL_ACCEPTANCE_REQUIRED` / version compare | **Re-accept on version change** | Accept, then continue |
| 12 | Location permission denied / GPS off | geolocator/permission_handler | **Location off** state (Set your location / Nearby) | Settings deep link; manual landmark still shown |
| 13 | Intent expired while waiting | `intent.updated {expired}` / FCM / `INTENT_EXPIRED` | **Intent expired (Renew)** | `POST /v1/intents/:id/renew` |
| 14 | Request timed out / declined | `request.updated` / FCM | **Declined/timed out** → "Still searching nearby…" | Keep searching; that person hidden for this search |
| 15 | Request limit | 409 `REQUEST_LIMIT_REACHED` / 429 `REQUEST_RATE_LIMITED` | **Request limit (3 pending)** | Wait or cancel a pending request |
| 16 | Empty radar | `GET /v1/nearby` returns `[]` | **Empty** (auto-widens 50 → 100 → 200 → 500 m every 20 s; wait in background) | User choice |
| 17 | UPI app missing / payer returns without paying | `url_launcher` returns false / user returns | Fallback sheet: copy UPI ID + amount; "Did your payment go through?" | Manual mark sent; only the host confirms |
| 18 | Host drops out | `group.updated {host_needed}` | **Host dropped out** (become host / close) | 10-min `group.host-dropout` job closes the group if nobody takes over |
| 19 | Group full | 409 `GROUP_FULL` | **Group full** | — |
| 20 | Message send fails | Outbox send error | Pending tick, then failed tick with Retry | Auto-retry on reconnect; idempotent |
| 21 | Job overdue after sleep | Scheduler finds `runAt < now` | Slightly late reminder/expiry; state already correct thanks to time-filtered reads | Overdue jobs run in order on wake |
| 22 | Platform app not installed | Android intent fails | Opens Play Store listing (text label only) | — |

---

## 9. Deployment topology and configuration

```mermaid
flowchart LR
  Dev["Developer machine<br/>local Nest (:3000) + Atlas (dev DB user)<br/>Android emulator → 10.0.2.2:3000"]
  GH["GitHub (public, MIT)<br/>Actions CI · manual release (tag + GitHub Release with APK)"]
  RenderS["Render free service<br/>render.yaml · Docker (fallback: native Node)"]
  AtlasC["Atlas Free cluster · Mumbai<br/>least-privilege user · TLS · 0.0.0.0/0"]
  FB["Firebase nearbae-in<br/>Auth · FCM · App Check · Hosting · Crashlytics · Analytics"]
  Play["Google Play<br/>closed testing → production"]
  GH -- auto-deploy main --> RenderS
  GH -- "firebase deploy --only hosting (manual / CI)" --> FB
  GH -- AAB --> Play
  RenderS --> AtlasC
  RenderS --> FB
  Dev --> AtlasC
  Dev --> FB
```

**One Firebase project, no flavors (ADR 0014).** Environments differ only in configuration:

| Setting | Local development (debug) | Release / closed testing |
|---|---|---|
| App config (`--dart-define-from-file=config/local.json` or `release.json`, from the `.example` files) | `API_BASE_URL`/`SOCKET_URL` = `http://localhost:3000` (`adb reverse tcp:3000 tcp:3000` on a USB phone; `10.0.2.2` on the emulator), `ENABLE_DEV_TOOLS=true` | `https://nearbae-api.onrender.com`, `ENABLE_DEV_TOOLS=false` |
| `WEB_BASE_URL` | `https://nearbae-in.web.app` | same |
| App Check provider | `AndroidDebugProvider` (`kDebugMode`); debug tokens registered only for named developer devices and rotated (ADR 0025) | Play Integrity |
| Dev menu (spec §18, ADR 0031 #11) | Debug & profile builds (`kDebugMode \|\| kProfileMode`); long-press version in Settings (Nearby states, location override, API URL, socket status, seed button) | compiled out of release |
| Server `.env` (`apps/server/.env.example`; the example defaults are the safe production values) | local `.env` only: `NODE_ENV=development`, `APP_CHECK_ENFORCE=false`, `ENABLE_DEV_ROUTES=true`, `CIRCLES_ENABLED=false` | Render env: `NODE_ENV=production`, `APP_CHECK_ENFORCE=true`, `ENABLE_DEV_ROUTES=false`, `CIRCLES_ENABLED=false`, `ADMIN_UIDS=<uid,…>`. The boot check refuses any other combination while `RENDER` is set |
| Database | Atlas, separate `nearbae_dev` database name with its own DB user (recommended) | `nearbae` database |
| Seed users | allowed (`isSeed`) | refused (dev routes off) |

Because there is one project:
- Debug and release share Firebase Auth users, Analytics and Crashlytics. Debug builds turn Analytics collection **off** (`setAnalyticsCollectionEnabled(!kDebugMode)`), and Crashlytics tags the build mode.
- Seed data never runs against the production DB because dev routes cannot be mounted on Render (boot check on `RENDER`).

**Secrets:**
- `.env` (git-ignored) holds `MONGODB_URI` and `FIREBASE_SERVICE_ACCOUNT_BASE64`, and Render env vars hold the same keys.
- `google-services.json` is git-ignored.
- Release signing keys live in GitHub secrets.
- The repo contains only `*.example` files.

---

## 10. Observability

| Signal | Where | Notes |
|---|---|---|
| Server request logs | pino (JSON) → Render log stream | `reqId`, method, route template, status, latency, `userId` (ObjectId only). **Never:** tokens, email, UPI ID, coordinates, message bodies. |
| Socket metrics | pino debug + counters | connected sockets, emits per type, FCM success/failure |
| Job health | `jobs` (`failed`, `lastError`) | Admin endpoint lists failed jobs |
| Storage | admin `/health` | `storageSize` alert above 300 MB |
| Crashes | Crashlytics | fatal + non-fatal (with `X-Request-Id`); user identifier = opaque user ID, not email |
| Product analytics | Firebase Analytics | spec §19 events only, no PII parameters; collection off in debug |
| Uptime | cron-job.org history | failure email to the human |

---

## 11. Module map (server)

| Module | REST (spec §6.3) | Emits | Jobs |
|---|---|---|---|
| auth, users | `/v1/auth/session`, `/v1/me*` | `session.revoked` | `account.purge` |
| circles | `/v1/circles*`, `/v1/circle-invites/:code` *(v2, switched off in v1 via `CIRCLES_ENABLED=false`)* | — | — |
| intents, nearby | `/v1/intents*`, `/v1/nearby` | `intent.updated`, `nearby.changed` | `intent.expiry-notice`, `intent.expire` |
| requests | `/v1/requests*` | `request.incoming`, `request.updated` | `request.expire` |
| groups | `/v1/groups/:id*` | `group.updated`, `message.created` | `group.host-dropout`, `group.delivery-reminder`, `group.purge` |
| runs | `/v1/runs*` *(v2, switched off in v1)* | `run.updated` | `run.reminder`, `run.start` |
| ratings | `/v1/groups/:id/ratings` | — | — |
| safety | `/v1/blocks*`, `/v1/reports` | `nearby.changed {removed}` on block | — |
| notifications | `/v1/notifications*`, `/v1/me/devices*` | `notification.created` + FCM | — |
| legal, app config | `/v1/legal/current`, `/v1/app/config` | — | — |
| admin | `/v1/admin/*` (staff admin: claim `admin: true` + UID in `ADMIN_UIDS`; no circle admins in v1) | `session.revoked {suspended}` | — |
| health | `/health` | — | — |
| dev | `POST /v1/dev/seed`, `DELETE /v1/dev/seed` (only `ENABLE_DEV_ROUTES=true` in local `.env`; staff admin only) | as above (seed users auto-respond from Phase 5) | — |
