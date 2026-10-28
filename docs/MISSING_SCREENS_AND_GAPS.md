# Master key academy — Missing Screens and Gaps

**Planning audit only.** No application code, routes, dependencies, or backend contracts were changed.
**Audited:** 2026-10-26
**Companion inventory:** [`MASTER_SCREEN_INVENTORY.md`](MASTER_SCREEN_INVENTORY.md)
**Roadmap:** [`SCREEN_IMPLEMENTATION_ROADMAP.md`](SCREEN_IMPLEMENTATION_ROADMAP.md)

## 1. Verdict

The current app is a **strong locally interactive demo** with **94 existing screen surfaces** (91 production customer-facing, 3 debug-only). It is **not production screen-complete**:

- **2** existing surfaces are `COMPLETE`.
- **45** existing surfaces need completion/fixes: **10 `PARTIAL` + 5 `UI_ONLY` + 30 `MOCK`**.
- **44** production surfaces are `LEGACY` marketplace/study screens that require a keep/migrate/remove decision; **3** additional legacy screens are debug-only.
- **6** standalone customer-facing screens are missing.
- **38** existing screens need API/backend integration; `ReminderPreferences` additionally needs push infrastructure.
- **3 of 94** surfaces have current human visual evidence: Flutter splash and login pass; native splash fails on brand identity.

The largest gap is not missing UI. It is that the **real authenticated account and the candidate approval/level/entitlement domain are disconnected**, and nearly all dental data/security is local, in-memory demo state. The app must not be described as a production learning, identity, video, quiz, discussion, notification, or commerce platform yet.

## 2. Confirmed missing standalone screens — 6

These are counted only because no existing surface provides the complete user-facing purpose. Required states that belong inside existing screens are **not** inflated into missing screens.

| ID | Priority | Proposed screen / surface | Suggested route | Why it is missing | Existing reusable pieces | Required dependency | Acceptance criteria |
|---|---|---|---|---|---|---|---|
| M1 | `P0` | Global app/status surface | Root-level surface; optional internal `/status/:kind` | No root state for offline, network failure, server error, 401/session expired, 403, maintenance, or retry. `runTask()` only shows a toast. | `AppErrorWidget`, `AppBanner`, `AppEmptyState`, `AppLoading`, `InternetConnectionService` | Error taxonomy/API envelope; maintenance flag; session-expiry policy | One consistent, accessible status treatment for offline/API/auth/maintenance; safe retry; no raw `DioException`; preserves intended return route; tests for every variant |
| M2 | `P1` | Update required / recommended | Blocking overlay or `/update-required` | `VersionUpdateService` exists but is never invoked at startup. No blocking mandatory update state. | `VersionUpdateService`, store IDs/config | Approved store IDs/version policy; mandatory/optional policy | Optional and mandatory modes; store handoff; no navigation bricking; works offline; tested |
| M3 | `P1` | Unknown route / 404 | GoRouter `errorBuilder` or `/404` | Router has no `errorBuilder`; unknown paths show the framework fallback. | `AppEmptyState`, `AppScaffold` | Approved recovery destination | Friendly 404; Go Home/Sign in; preserves safe context; does not leak internal paths; test unknown route |
| M4 | `P2` | About Master key academy | `/about` | No About screen or version/privacy/support links. | App version packages, `AppBrand`, legal routes | Approved copy, version/support contacts | Product description; version/build; links to Terms/Privacy/Support; accessible and localized |
| M5 | `P1` | Notification settings | `/profile/notifications` or replace `/student/reminders` | `ReminderPreferencesScreen` is one local study-reminder switch, not channel/type settings. No push permission or notification preferences. | `ReminderPreferencesScreen`, notification types in `CandidateCubit` | Push provider; preference contract; OS-permission policy | Per-type/channel controls; permission explanation; server persistence; states for denied/disabled; no duplicate legacy reminders screen |
| M6 | `P2` | Account deletion | `/profile/delete-account` | No deletion request/confirmation flow. | Auth repository, settings patterns, dialogs | Deletion policy, backend endpoint, legal/retention rules | Explains consequences; re-auth/confirmation; handles failure; signs out and clears local state; policy-compliant; only shipped if product/legal approve |

**Not counted as missing:** an **Account Blocked** screen. `VerificationStatusScreen` already renders a blocked state. It is a gap (no support/reset action, server status, notification), not a new screen. The same rule applies to approved/rejected, upload progress, device pending, quiz locked, activation confirmation, and similar embedded states.

**Current required-surface tally:** 91 existing customer-facing + 6 missing = **97 audited production surfaces**; including 3 debug screens = **100 existing/audited surfaces**.

## 3. Embedded states that must be completed inside existing screens

| State/behavior | Host screen | Current gap | Required treatment |
|---|---|---|---|
| Account blocked | `VerificationStatusScreen` | Message only; no support/reset action; local debug status | Server status, reason, support path, permitted actions, notification |
| Application approved/rejected | `VerificationStatusScreen` | Local status; rejection reason demo | Server-authoritative transition, resubmission rules, notification/deep link |
| Document upload progress, cancel, retry | `DocumentVerificationScreen` | Simulated loop and filename selection | Real upload, cancellation, progress, retry, file validation, storage/scan status |
| My documents / replace / delete | `VerificationStatusScreen` + document screen | Selected filename only | Document metadata, replacement/deletion policy, reviewer outcome |
| Course activation confirmation | `MyLevelScreen`, `LevelLibraryScreen`, `DentalModuleScreen` | Notice text and dates only; courses activated only in debug | Admin-confirmed activation event, candidate confirmation, notification, refresh |
| Course activation/expiry/revocation/suspension | `DentalModuleScreen`, gates | Local entitlements; tested locally | Server-authoritative state; offline read model; expiry timer/refresh behavior |
| Device change request / pending | `DeviceInfoScreen` | Four status labels; no request form | Request, pending, rejection, admin reset, audit trail |
| Quiz locked / attempts exhausted | `DentalQuizScreen` | Unlimited retries; no attempt cap | Server policy, lock reason, next-available time, support path |
| Quiz question navigator | `DentalQuizScreen` | Only previous/next | Answered/unanswered overview and direct jump |
| Official timer/submission/scoring | `DentalQuizScreen` and result | Local two-question demo; no timer | Server duration/submission/scoring/pass mark and durable attempt |
| Notification types/payload/deep links | `NotificationsScreen` | Four static IDs; local read state | Typed payloads for approval, activation, expiry, device, quiz, announcement; exact target mapping |
| Session expired/unauthorized | `AuthGate` | Redirects unauthenticated/unverified only | Global 401/session-expired behavior, return-to, secure token refresh/logout |
| Offline/maintenance/server failure | none | Toast only | M1 |
| Update required | none | Unwired service | M2 |
| Unknown route | none | No `errorBuilder` | M3 |
| Legal consent/history | Terms/Privacy | Demo text, no consent record | Approved text, versioning, consent/accepted date if legally required |
| Google sign-in | `SignupScreen` | Shows unavailable | Real OAuth or remove the affordance |
| Password/session lifecycle | Auth screens | API client exists; refresh/expiry/device runtime unverified | Contract tests and device verification |
| About/account deletion | Account settings | Absent | M4, M6 |

## 4. Existing screens requiring completion

### 4.1 `PARTIAL` — 10

| Screen | Main gap |
|---|---|
| Native launch splash | Placeholder `DF` logo and brand mismatch |
| Sign in | Backend/session E2E unverified |
| Sign up | Current visual revalidation pending; backend E2E and Google path unverified |
| Forgot password | Email delivery and deep-link reset unverified |
| Verify email | Real token/email/deep-link round-trip unverified |
| Reset password | Backend completion/deep-link entry unverified |
| Change password | API/device runtime unverified |
| Auth required | Legacy prompt; unclear current entry point |
| Edit profile | Real auth API path unverified; local fallback |
| Account settings | Missing About/notification settings/deletion; duplicate links |

### 4.2 `UI_ONLY` — 5

| Screen | Main gap |
|---|---|
| Terms / Privacy | Placeholder/demo legal copy |
| Content protection policy | Communicates policy but does not enforce recording/screenshot/device controls |
| Help and support hub | Static links only; no ticket state |
| FAQ | Static copy; no product/legal approval |
| Reminder preferences | One local switch; not real notification settings |

### 4.3 `MOCK` — 30

| Group | Screens | Main gap |
|---|---|---|
| Candidate verification | Welcome, code demo, profile, review, document, verification status (6) | In-memory data; no API, upload, reviewer, admin approval, persistence |
| Home tabs | Dashboard, level, learning, discussions, profile (5) | All tabs read local candidate state |
| Dental core | Dashboard, history, my level, library, module (5) | Local level/entitlements; no admin activation |
| Dental learning | Lecture, player (2) | Simulated player; static lecture media |
| Dental quiz | Quiz, result (2) | Local question bank/scoring; unlimited retries |
| Community/device/announcements | Ask list, composer, detail, conversation, dental announcements, announcement detail, device (7) | Local posts and reports; demo announcements; no device binding/reset |
| Notifications | Center, detail (2) | Static content/local read state |
| Support | Contact support (1) | Fake local submitted state |

### 4.4 `LEGACY` — 44 production + 3 debug

The 44 production legacy surfaces are the generic marketplace, learning, payment, certificate, profile-statistics/purchase, study tools, student hub, community extensions, reminders, and feedback. They remain registered even when not linked from the candidate experience. The 3 debug-only screens are `LegacyCatalogScreen`, `DentalScenarioScreen`, and `UiShowcaseScreen`.

They need explicit disposition:

- **Remove:** duplicate generic payment/enrollment/study surfaces that are not in the confirmed product.
- **Migrate:** useful course extension patterns only if product confirms them.
- **Keep behind debug:** regression catalog/scenario picker, never release.
- **Never expose:** generic marketplace checkout/certificate as dental entitlement or accreditation.

## 5. Priority gap backlog

### P0 — release-blocking

| Gap | Evidence | Consequence | Required outcome |
|---|---|---|---|
| Candidate domain is in-memory and disconnected from the authenticated account | `CandidateCubit`; no repository; state resets on restart | Approval, level, documents, entitlements, progress and quizzes are not durable or user-account-bound | Backend candidate repository; hydrate on session; persist writes; cache read model; clear on logout |
| No server-authoritative candidate/admin contract | No Laravel project/API schema | Admin activation and approval cannot work | Agreed API/data contract + staging environment |
| Per-course admin activation is absent | Only `setDemoScenario`/`activateDemoCourse` in debug | Candidate cannot obtain a course in production | Admin-activated entitlement APIs; candidate read/refresh; activation notification |
| Real authentication/session lifecycle not E2E verified | Auth client exists; tests use fakes | Could fail on token expiry, refresh, deep links, secure storage, device headers | Contract tests and device E2E; M1 session-expired handling |
| Single-device authorization not enforced | Local `DeviceStatus`; comments say client checks are not security | One-device policy can be bypassed; no reset workflow | Server binding, denial states, reset request/admin reset, audit |
| Video is simulated | `DentalPlayerScreen`; demo modes only | Core learning cannot be delivered | Signed streaming URLs, HLS/player, progress sync, revocation, playback errors |
| Content protection is only copy | `ContentProtectionScreen` | Recording/device restrictions not operational | Native screen-capture/recording policy where supported; no false security claim |
| Quiz is local and unlimited | `DentalQuizScreen`, `DentalQuestions` | Results have no official validity | Server question bank/timer/attempt/submission/scoring/pass mark |
| No global session/error/offline surface | No router error builder; toast-only network failure | Users can be stranded or see raw failures | M1 and consistent failure mapping |
| Legal text is demo | `LegalDocumentScreen` | Cannot legally release terms/privacy | Approved legal copy/versioning |

### P1 — required for first production candidate release

| Gap | Evidence | Required outcome |
|---|---|---|
| Document upload/review is fake | Local picker/simulated upload | Real upload, validation, review status, replace/resubmit |
| Notifications are demo | Static IDs; local read state | Typed notifications, push, deep links, read sync, notification settings (M5) |
| Discussions/reporting are local | `DentalPost`, local cubit | Server threads, moderation, report delivery, rate limits |
| Device reset request absent | `DeviceInfoScreen` | Request/pending/admin reset flow |
| Account-blocked experience incomplete | Blocked state exists | Reason, support, permitted actions, notification |
| Support is fake | `ContactSupportScreen` local submit | Ticket/email delivery, acknowledgement, status |
| Update/404 screens absent | Unwired service; no errorBuilder | M2, M3 |
| Signup visual/accessibility not revalidated | Source fixes; no current screenshot | Current iPhone/Android, 320 px, large text, RTL, keyboard checks |
| No Android device QA | No emulator connected | Android visual/navigation/secure-storage/back-button QA |
| Candidate/real-auth onboarding transition unclear | Startup uses candidate local state | Approved account→candidate mapping and blocked/incomplete handling |

### P2 — product completeness and cleanup

| Gap | Required outcome |
|---|---|
| About Master key academy | M4 |
| Account deletion | M6, if policy requires |
| Legacy marketplace/study screens | Keep/migrate/remove decision; remove debug from release |
| Duplicate dashboard | Consolidate Home dashboard and `/dental/dashboard` |
| Duplicate settings/profile links | Single information architecture |
| Demo code screen overlaps email verification | Retire or merge |
| `ReminderPreferences` vs notification settings | Replace with real settings surface |
| Legacy payment/statistics/purchase history | Remove from candidate product or explicitly scope as non-dental |
| English dental content in Arabic UI | Content-localization strategy or documented English-only policy |
| Accessibility coverage beyond shell | Semantics, focus order, contrast, touch targets, large text on all screens |
| Certificate status | Demo-only; no accredited dental certificate exists |

## 6. Backend and data contracts required

No authoritative API contract exists. The following are **capability contracts**, not invented endpoint paths.

| Contract area | Needed data/operations | Screens unblocked |
|---|---|---|
| Session/auth | Login, signup, refresh, logout, email verification, reset/change password, current user | A4–A8, A10, H1–H2 |
| Candidate account | Candidate record linked to account; profile, status, level, role, blocked reason | B1–B6, D1–D5, H2 |
| Documents | Upload intent, multipart upload, metadata, validation/scan status, reviewer outcome, replacement | B5–B6 |
| Admin activation | One record per candidate/course: activated_at, expires_at, status, actor, reason | D3–D5, course activation states |
| Device authorization | Device/install binding, current-device check, reset request, admin reset, audit | G7, startup, player |
| Course catalog | Levels, courses, lectures, resources, published state, ordering | C2–C3, D3–D5, E1 |
| Media access | Playback authorization, signed URL/manifest, expiry, revocation | E2 |
| Progress | Position/resume, completion, timestamps; server write/read | C3, D1–D2, E2 |
| Quiz | Question bank, correct answers server-side, timer, attempts, submission, score, pass mark | F1–F2 |
| Discussions | Threads, replies, moderation state, reports, pagination | G1–G4 |
| Announcements | Published items, targeting, read state | G5–G6 |
| Notifications | Typed payload, targeting, push token, read state, preferences | G8–G9, M5 |
| Support | Ticket/message submission, delivery, state | H7 |
| Legal/about | Versioned legal copy, about/version/support metadata | A9, M4 |
| Account deletion | Policy, re-auth, deletion job, local/session cleanup | M6 |
| App config | Minimum/recommended version, maintenance, store URLs | M1–M3 |

## 7. Admin and external dependencies (not mobile screens)

These are not missing Flutter screens and must not be added to the candidate app.

| Dependency | Why it blocks the mobile product |
|---|---|
| Laravel/Filament admin candidate review | Approve/reject documents and level assignment |
| Admin course activation/revocation | One-device, per-course entitlement source of truth |
| Payment/subscription record | Determines which courses admin may activate |
| Device binding/reset administration | Enforces one-device policy and recovery |
| Media pipeline and signed delivery | Real lectures and secure playback |
| Question bank/scoring service | Official quizzes and durable attempts |
| Moderation/ticket operations | Discussions, report handling, support |
| Push provider | Notifications and settings |
| Legal/consent approval | Terms/privacy/account deletion policy |
| Store/version release configuration | Update-required behavior |

## 8. Navigation, route, and information-architecture gaps

- **No GoRouter `errorBuilder`.** Unknown or malformed paths have no product recovery surface.
- **No root-level session/error redirect.** `AuthGate` protects only specific routes and handles only authenticated/unknown/unverified/unauthenticated.
- **44 production legacy routes remain registered** even though the candidate journey does not link to most of them. Deep links can reach template commerce/study flows.
- **Three debug routes are correctly `kDebugMode`-guarded**, but the generic marketplace routes are not.
- **Two dashboards**: Home tab 0 and `/dental/dashboard` overlap.
- **Two profile/settings information architectures**: Home tab 4 and `/profile/settings` overlap, especially verification/device links.
- **Duplicate settings**: `/student/reminders` is a local study switch; missing notification settings must replace or explicitly supersede it.
- **Duplicate verification**: `/dental/code-demo` and the real email verification flow both exist.
- **No candidate entry point for course activation/status refresh** because activation is admin/debug-only.
- **No deep-link/universal-link configuration** for verification/reset, and no app URL scheme was found. Auth entry depends on in-app navigation/query parameters.
- **Legacy `AuthRequiredScreen`** has no clear current entry path.
- **No About route**, no privacy controls, no deletion route.
- **No route-level QA** for 404, maintenance, update, account-blocked, or expired-session variants.

## 9. Business-rule gaps

| Rule | Current evidence | Gap |
|---|---|---|
| Level classifies; course access is per entitlement | `canBrowseLevel` vs `canAccessCourse`; `DentalAccessGate` | Correct local model, but no server authority/persistence |
| Admin manually activates each course | Debug-only activation | No production admin sync; candidate cannot activate |
| One active device | Local device statuses | No server binding/reset/audit |
| Approval gates access | Local `VerificationStatus` | No reviewer/API; debug approval only |
| Pending/rejected/blocked states block access | Local gates | No server reason/actions/notifications |
| Expiry/revocation/suspension blocks access | Local entitlement status + tests | No server enforcement/refresh; local clock only |
| Course-specific progress/quizzes/discussions | Local state filtered by entitlement | No durable per-course data |
| Video must be protected | Policy screen only | No technical protection |
| Quiz officialness | Local 2-question/demo pass mark | No official quiz policy |
| Notifications for approval/activation/expiry | Demo static items | No typed events/push |
| Legal/consent | Demo legal copy | No approved text/consent record |
| No Firebase requirement | App uses custom auth/Dio | Preserve; no Firebase introduced |

## 10. Visual, accessibility, RTL, and content gaps

### Current visual evidence

- **2 accepted**: Flutter splash, login.
- **1 rejected**: native splash still shows `DF`, inconsistent with `Master key academy` and the current app icon.
- **91 not visually tested** in the current build.
- iOS home-screen display name is truncated (`Masterkeyacad…`) despite the full `CFBundleDisplayName`.
- Signup previously had clipping/contrast problems; source fixes exist but the current screen is not visually accepted.

### Design-system findings

- Most product screens use `MedicalScreen`, `MedicalPanel`, `AppSpacing`, `AppBorders`, theme colors, and shared `App*` widgets.
- The onboarding illustration layer contains an intentional inline palette; this is not by itself a defect, but should be treated as illustration-only rather than a second theme.
- Screen-level hardcoded hex/spacing was not found as a systemic problem in the new dental/auth screens; source review still needs visual confirmation.
- Legacy screens are visually generic and may not match the candidate product language.
- Demo banners/notices are used honestly in many places; production must remove or replace them deliberately.

### Accessibility/RTL gaps

- Onboarding and the five-tab shell have meaningful RTL/large-text/small-screen tests.
- Signup, login, candidate, dental player, quiz, community, notifications, support, and legacy screens lack equivalent RTL/large-text coverage.
- Screen-capture/recording guidance needs native accessibility and policy wording.
- Adaptive/Cupertino behavior is not screen-by-screen verified.
- No systematic semantics/focus-order audit exists for icon-only controls, player controls, quiz options, or forms.
- Arabic UI labels exist, but dental lecture/quiz/discussion content is largely English.

## 11. Security and privacy gaps

- Client entitlement checks are **not security**. Server must authorize every course, media, quiz, progress, discussion, and notification request.
- The document picker captures only a local filename; no real file upload, validation, malware scan, or secure storage.
- Real secure-storage and device-header behavior is not verified on a physical device.
- No DRM/HLS signed URLs, moving watermark, screenshot/recording enforcement, or download control exists.
- Reports/moderation are local; no abuse handling.
- Support does not create a real ticket.
- No account deletion, consent history, or privacy controls.
- Demo certificates are explicitly non-accredited and must not be presented as credentials.
- Debug scenario routes are registration-guarded by `kDebugMode`, but must be confirmed absent from release artifacts.

## 12. Legacy, duplicate, and dead-path findings

| Finding | Evidence | Recommendation |
|---|---|---|
| Generic marketplace is still route-live | 44 production `LEGACY` surfaces in inventory | Product decision: remove/hide/migrate; do not market as dental |
| Generic demo checkout/certificates | `checkout_screens.dart`, `certificate_screens.dart` | Not a dental entitlement path; remove from candidate UX unless deliberately scoped |
| Demo candidate verification code | `/dental/code-demo` | Retire/merge with real email verification |
| Debug scenario picker | `/debug/dental-scenarios` | Never production; use real admin |
| Legacy catalog | `/debug/legacy-catalog` | Debug regression only |
| UI showcase | `/debug/ui-showcase` | Debug only |
| Duplicate dashboard | Home tab 0 + `/dental/dashboard` | Consolidate information architecture |
| Duplicate profile/settings | Home tab 4 + `/profile/settings` | One source of navigation truth |
| Reminder vs notification settings | `/student/reminders` + missing M5 | Replace/extend; do not ship both |
| Legacy auth-required prompt | `/auth-required` | Remove or reconnect to a real flow |
| Legacy statistics/purchase history | `/profile/statistics`, `/profile/purchases` | Remove or re-scope away from dental |
| 29 study destinations | Study-wave routes | Confirm product scope; otherwise retire |

## 13. Test gaps

Current evidence: **66 tests passing**, **31 inventory rows covered**, **13 partially covered**, **50 with no direct automated coverage**.

Missing test areas:

- Real backend/auth contract, token expiry/refresh, email delivery, reset/verification deep links.
- Candidate repository persistence/hydration and account-to-candidate mapping.
- Admin approval/activation/expiry/revocation against server responses.
- Server device binding/reset and session invalidation.
- Real media authorization/playback/errors/revocation.
- Official quiz timing/attempt cap/submission/score.
- Discussion moderation/report delivery/pagination.
- Notification payload routing, push permissions, read sync, settings.
- Support ticket submission/acknowledgement.
- Global offline/401/403/5xx/maintenance/update/404 states.
- Account blocked actions and account deletion.
- Signup current visual/layout regression, keyboard/scroll, contrast, 320 px, large text.
- RTL and text-scale coverage for auth, candidate, quiz, player, community, notifications, support, legacy.
- Android emulator/device regression, back button, safe area, secure storage, deep links.
- Golden tests for critical screens once visual acceptance is defined.
- Release-build verification that debug routes are absent.

## 14. Assumptions and unknowns

- No authoritative Laravel/admin/API schema, proposal PDF, legal text, or approved Figma update is available.
- The intended backend is a custom API (not Firebase); preserve the existing Dio/Laravel direction.
- Admin activation is manual and one course at a time; payment entitlement policy is not defined.
- Exact quiz policy (timer, attempts, pass mark, review rules) is unknown; the current 2-question/2-point threshold is demo-only.
- Exact device-reset policy and support response times are unknown.
- Whether account deletion, Google sign-in, study tools, certificates, or marketplace features are in first-release scope is unknown.
- Whether English dental content may ship inside the Arabic UI is unknown.
- A production launch requires decisions on hosting, media security, push, store configuration, and legal compliance.

## 15. Release blockers and exit criteria

A candidate production release is blocked until:

1. Candidate identity, approval, level, documents, and entitlements are server-backed and persist across sessions/restarts.
2. Admin activation and expiry/revocation/suspension are authoritative and reflected in the app.
3. Session expiry/401, offline/network/server, maintenance, update, 404, and account-blocked behavior are handled globally.
4. Device binding and reset policy are server-enforced.
5. Real protected media and official quiz policy are implemented.
6. Notifications, discussions/moderation, support, and legal copy have real delivery/approval.
7. Debug scenarios are absent from release; production legacy screens are removed or explicitly scoped.
8. Screens are visually accepted on iPhone and Android, including RTL, large text, keyboard, small screens, and error states.
9. Security/privacy review signs off on media, documents, device, deletion, and legal requirements.
10. The test suite covers the production contracts and release gates above.

Until then, the honest product description is: **a polished, test-backed local candidate demo with substantial secondary template UI, pending backend and device hardening.**
