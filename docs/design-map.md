# Design map: spec §12 screens → `design/*.png`

The reference frames are Figma exports at **@2x** of 390×844 frames (1 logical px = 2 image px). The `design-fidelity-checker` agent and `/dod-check` use this map.

**Status key:**
- **ref:** a reference PNG exists; match it at 390×844.
- **variant:** an extra state or example of the same screen.
- **awaiting:** awaiting design reference; build from the §9 tokens and components and list it in the phase report.
- **implemented:** built in the app; the screen class (and golden name, if any) follows.
- **outdated:** do not use (spec §12: sign-in is Google + email link, not phone).

| Feature | Screen / state (spec §12) | Reference file | Status |
|---|---|---|---|
| onboarding | Splash (animated logo + radar ping) | `Splash.png` | ref |
| onboarding | Splash: nearby activity frames | `Splash · Nearby activity B.png`, `… C.png`, `… D.png` | variant (animation keyframes) |
| onboarding | Onboarding 1 "Save the fee" | `Onboarding · Save the fee.png` | ref |
| onboarding | Onboarding 2 "Find neighbours" | `Onboarding · Find neighbours.png` | ref |
| onboarding | Onboarding 3 "Pool safely" | `Onboarding · Pool safely.png` | ref |
| auth | Sign in (Continue with Google / with email) | `Phone sign-in.png` | **outdated**; awaiting |
| auth | Enter email | — | awaiting |
| auth | Check your email (Open mail app, resend in 30 s) | `Verify phone.png` | **outdated**; awaiting |
| auth | Link expired / invalid | — | awaiting |
| legal | Age confirmation (18+) + Terms/Privacy acceptance | — | awaiting |
| legal | Terms viewer · Privacy viewer | — | awaiting |
| legal | Re-accept on version change | — | awaiting |
| profile_setup | Set up your profile | `Set up your profile.png` | ref |
| circles | Choose a circle | `Choose a circle.png` | v2 (switched off in v1) |
| circles | Request a new circle | `Request a new circle.png` | v2 (switched off in v1) |
| circles | Verify your circle | `Verify your circle.png` | v2 (switched off in v1) |
| circles | Women-only circle | `Women-only circle.png` | **removed** (ADR 0031) |
| circles | Invite friends (share link) | — | v2 (switched off in v1) |
| location | Set your location | `Set your location.png` | ref |
| location | Location off | — | awaiting (built from design-system pieces; awaiting design reference) |
| home | Home | `Home.png` | ref |
| home | First-time Home, loading, error, offline | — | awaiting |
| intent | "What do you need?" sheet | `Post intent.png` | ref |
| nearby | Radar + list + live-intent strip | `Nearby.png` | ref |
| nearby | Declined / timed out (still searching) | `Nearby · Searching after timeout.png` | ref |
| nearby | Searching, Empty, Background waiting, Intent expired (Renew), Request limit (3 pending), Offline, Location off, Server waking, Error | — | awaiting |
| requests | Request sent (countdown, cancel) | `Request sent.png` | ref |
| requests | Request sent, other examples | `Request sent · Kunal.png`, `Request sent · Neha.png` | variant |
| requests | Incoming request | `Incoming request.png` | ref |
| match | Match found | `Match found.png` | ref |
| match | Match found: entrance animation start | `Match found · Entrance.png` | variant (motion keyframe) |
| group_order | Chat (new group) | — | awaiting; implemented: `GroupPage` (chat card) |
| group_order | Pay (UPI / Pay in cash) | `Group chat · Pay.png` | ref; implemented: `GroupPage`, golden `group_order_pay_default` |
| group_order | Did your payment go through? | `Group chat · Did you pay_.png` | ref; implemented: `GroupPage` |
| group_order | Host: confirm payment | `Host · Confirm payment.png` | ref; implemented: `GroupPage` (host payment cards) |
| group_order | Payment pending (remind) | — | awaiting; implemented: `GroupPage` |
| group_order | Paid | `Group chat · Paid.png` | ref; implemented: `GroupPage` |
| group_order | Host: place the order (items to add, Open app, Mark order placed) | `Host · Place the order.png` | ref; implemented: `GroupPage`, golden `group_order_place_order_ready` |
| group_order | Item unavailable | `Group chat · Item unavailable.png` | ref; implemented: `GroupPage` (item editor sheet) |
| group_order | Ordered | `Group chat · Ordered.png` | ref; implemented: `GroupPage` |
| group_order | Handover (meeting point, quick replies) | `Group chat · Handover.png` | ref; implemented: `GroupPage`, golden `group_order_handover_ordered` |
| group_order | Received | `Group chat · Received.png` | ref; implemented: `GroupPage` |
| group_order | Read-only (48 h) | `Group chat · Read-only.png` | **removed** (ADR 0031, ADR 0034) |
| group_order | Leave group | `Group chat · Leave group.png` | ref; implemented: `GroupPage` (overflow menu) |
| group_order | Host dropped out, Group full, Find another person | — | awaiting; implemented: `GroupPage` (overflow menu) |
| ratings | Rate the order | `Rate the order.png` | ref; implemented: `RatingPage` (`/ratings/:promptId`) |
| runs | Order runs list | `Order runs.png` | ref |
| runs | Create an order run | `Create an order run.png` | ref |
| runs | Add your item to a run | `Order run · Add your item.png` | ref |
| runs | Joined (Leave run) | `Order run · Joined.png` | ref |
| runs | Run starting → group | — | awaiting |
| notifications | Inbox (grouped by day) | `Notifications.png` | ref; implemented: `InboxPage` (`/notifications`), golden `inbox_loaded` |
| notifications | Empty state | — | awaiting |
| safety | Report or block | `Report or block.png` | ref; implemented: `ReportSheet`, golden `report_sheet`; safety reasons instead of item problems (ADR 0036 #3) |
| safety | Blocked users | `Blocked users.png` | ref; implemented: `BlockedUsersPage` (`/settings/blocked`), golden `blocked_users_page`; the filled list is awaiting |
| settings | Profile & settings (stats) | `Profile & settings.png` | ref; implemented: `ProfilePage`, golden `profile_page` |
| settings | Edit profile | `Edit profile.png` | ref; implemented: `EditProfilePage` (`/profile/edit`), golden `account_pages` |
| settings | Order history | `Order history.png` | ref; implemented: `OrderHistoryPage` (`/orders`), golden `orders_history_loaded` |
| settings | Notification settings | `Notification settings.png` | ref; implemented: `NotificationSettingsPage` (`/settings/notifications`), golden `notification_settings_loaded`; switches instead of arrows, v1 categories (ADR 0035) |
| settings | Privacy settings | `Privacy settings.png` | **removed** (ADR 0036 #2) |
| settings | Open-source project | `Open-source project.png` | ref; implemented: `OpenSourcePage` (`/open-source`), golden `help_pages` |
| settings | Delete account (confirmation) | `Delete account.png` | ref; implemented: `DeleteAccountPage` (`/account/delete`), golden `account_pages` |
| settings | Appearance (System / Light / Dark), Log out | — | awaiting; implemented: `ProfilePage` |
| settings | Help & safety | — | awaiting; implemented: `HelpSafetyPage` (`/help`), golden `help_pages` |
| system | Account suspended | — | awaiting; implemented: `AccountSuspendedPage` (`/account/suspended`), golden `account_pages` |
| system | Update required (§16) | — | awaiting; implemented: `UpdateRequiredPage` (`/update-required`), golden `help_pages` |

**Coverage:** 51 PNGs: 43 refs, 6 variants, 2 outdated. All 51 are mapped. 20 rows are awaiting a design reference.

**Golden test naming:** use `<feature>_<screen>_<state>` in snake_case, for example `nearby_radar_default`, `group_order_pay_default`. Each golden is rendered at 360×800, 390×844 and 412×915, in light and dark, at 1.0× and 1.3× text scale (§9.7).

## Phase 1 implementation notes

- **`SavingsCounter` typography:** uses Inter 800 (number metrics) to match `design/Home.png`, deviating from `SPEC §9.2` (IBM Plex Mono) — pending designer confirmation.
- **Elevation tokens (`NbElevation`):** values are provisional (no Figma shadow values exported); revisit when the design system page exports shadows.
- **Intent sheet inputs (ADR 0026):** the "What do you need?" sheet (`Post intent.png`) will need two optional numeric inputs (free-delivery threshold and delivery fee); not in Figma yet — awaiting design reference.
- **Home placeholder page:** `apps/mobile/lib/features/home/presentation/pages/home_placeholder_page.dart` is a Phase 1 demo screen (not in Figma) and will be replaced in Phase 4.

## Phase 3 implementation notes

- **Built without Figma reference:** `Invite friends (share link)` and `Location off` are built from design-system pieces (`awaiting design reference`).
- **Invite-code examples (ADR 0030 #3):** the 6-character invite-code examples in the Figma designs are replaced with 8-character Crockford base32 codes.
- **Request a new circle form (ADR 0030 #4):** adds a **City** field and an optional **Landmark** field; location comes from "use current location" on that screen.
