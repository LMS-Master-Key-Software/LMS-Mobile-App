# Master key academy — Screen Implementation Roadmap

**Planning-only roadmap.** No screen, route, dependency, backend, or business-rule change is made in this task.
**Audited:** 2026-10-26
**Companion documents:** [`MASTER_SCREEN_INVENTORY.md`](MASTER_SCREEN_INVENTORY.md) · [`MISSING_SCREENS_AND_GAPS.md`](MISSING_SCREENS_AND_GAPS.md)

## 1. Target and sequencing principle

Target: a production-usable Master key academy candidate app in which authorization is server-authoritative, the authenticated account is connected to the candidate record, admin activation controls individual course access, media is protected, and all visible screens are honest about their real state.

The order below is deliberate:

1. Establish trustworthy identity and session behavior.
2. Establish the candidate/approval/document record.
3. Establish level and per-course access.
4. Deliver learning and media securely.
5. Deliver official assessment.
6. Deliver communication, notifications, and discussion.
7. Complete account/support/legal surfaces and remove unrelated legacy surfaces.
8. Harden global states, accessibility, RTL, visual QA, and release behavior.

Do not build polished dependent screens on an unverified account/entitlement contract. Do not call a screen “complete” because it builds or runs with local mock data.

## 2. Eight-batch summary

| Batch | Name | Primary screen IDs | Primary outcome | Main dependencies | Release gate |
|---|---|---|---|---|---|
| **1** | Authentication, onboarding, session foundation | A1–A11; M1 auth/session variants | Real account entry, recovery, verification, session lifecycle, and consistent branding | Auth API, SMTP/email, deep links, token refresh policy, store IDs later | No production access until auth/session E2E passes |
| **2** | Candidate verification, documents, approval | B1–B6; blocked-state completion | Durable candidate profile, document upload/review, approval/rejection/blocked states | Candidate API, object storage, admin review | No course UI until approval state is durable |
| **3** | Home, level, courses, and entitlements | C1–C5, D1–D5; activation confirmation | Server-synced level and one-course-at-a-time activation; direct-route enforcement | Candidate repository, catalog API, admin activation, entitlement API | Alpha candidate journey |
| **4** | Learning, player, progress, protection | E1–E3; G7 device states | Real protected playback, resume/progress, revocation, device policy | Media pipeline/signed URLs, player, progress API, device API, native policy | Beta learning journey |
| **5** | Quizzes and results | F1–F2; embedded quiz states | Official question delivery, timer/attempt policy, submission, scoring, review | Quiz API/scoring service, content authoring | Beta assessment |
| **6** | Notifications, discussions, announcements | G1–G9; M5 | Real typed notifications/push/settings, moderated discussions, published announcements | Push provider, notification/discussion APIs, moderation | Beta communication |
| **7** | Profile, support, legal, and legacy retirement | H1–H7; M4, M6; 44 production legacy surfaces | Complete account/support/legal surfaces; remove or explicitly retire unrelated screens | Legal approval, deletion/support APIs, product scope decision | Release candidate scope lock |
| **8** | Global states, accessibility, RTL, final QA | M1–M3 and all screens | 401/offline/server/maintenance/update/404 behavior, accessibility, RTL, Android/iOS acceptance | Error taxonomy, maintenance/version config, QA devices | Production release gate |

## 3. Batch details

### Batch 1 — Authentication, onboarding, and session foundation

**Why first:** Every candidate, entitlement, notification, and support action depends on a trustworthy identity/session. Current auth screens are `PARTIAL`; real backend/session behavior is unverified, and the native launch surface is brand-inconsistent.

**Scope**

- A1 native launch splash — replace `DF` asset with approved brand launch asset; align with app icon and Flutter splash.
- A2 Flutter splash/startup resolver — verify against real session and candidate hydration.
- A3 onboarding — re-accept current build at small screen/large text/RTL; confirm replay and completion.
- A4–A8 login, signup, forgot/reset/verify email — current visual acceptance, API E2E, errors, resend, expiry, deep links, keyboard/scroll.
- A9 legal routes — keep routes; approved copy is a Batch 7 dependency, but auth links must not break.
- A10 change password — real API, re-auth/session behavior.
- A11 auth-required prompt — decide whether to keep; otherwise retire it without leaving dead links.
- M1 auth/session slice — 401/session-expired behavior, safe return-to, logout/refresh, no stranded protected screen.

**Work remaining (for later implementation)**

- Confirm API request/response/error envelope and token refresh/logout semantics.
- Verify secure storage, device headers, and session restoration on real devices.
- Revalidate signup layout after the pinned-header/responsive changes; capture current iPhone and Android evidence.
- Decide Google sign-in scope: implement OAuth or remove the unavailable affordance.
- Configure verification/reset deep links or document an approved in-app alternative.
- Map backend failures to user-safe states; no raw transport errors.
- Align native and Flutter branding; decide the final approved logo asset.
- Ensure onboarding completion and session state do not conflict.

**Acceptance criteria**

- Login, signup, email verification, forgot/reset, change password, logout, refresh, and session expiry work against staging.
- New users are never treated as verified without server evidence.
- Verification/reset links land on the correct screen and preserve safe return location.
- Auth failures have retry, invalid/expired link, rate-limit, offline, and server-error states.
- Native splash, Flutter splash, and login are visually accepted on iPhone and Android.
- Signup is accepted at 320×568, 390×844, large text, RTL, and with keyboard open.
- No protected screen loops or exposes data during unknown/expired session.
- Debug routes are irrelevant to this flow and remain absent from release.

**Tests**

- Repository/bloc contract tests with success, failure, timeout, malformed payload, 401, 403.
- Session restore/refresh/expiry/logout tests.
- Deep-link tests if supported.
- Widget tests for error/loading/keyboard states; screenshot/golden acceptance.
- Android + iOS device/simulator smoke.

**Exit gate:** no production candidate work begins until a real account can enter and recover safely.

### Batch 2 — Candidate verification, documents, and approval

**Why second:** Approval and identity data must exist before level/course UI can be trusted. Current B1–B6 screens are local demos and reset on restart.

**Scope**

- B1 candidate welcome/consent — real one-device acknowledgment and policy version.
- B2 code demo — retire or merge into real email verification; do not ship a hardcoded-code verification screen.
- B3 candidate profile — server-backed profile fields and validation.
- B4 review — durable save and correct navigation.
- B5 document verification — real upload, progress, cancel/retry, validation, replacement, scan state.
- B6 verification status — server-driven unsubmitted/pending/approved/rejected/blocked; reason; resubmission; support path.
- Account-blocked completion inside B6 — support/reset actions and policy copy.
- G7 device status read model where it affects approval/access (full reset flow may span Batch 4).

**Work remaining**

- Define candidate record linked to authenticated account; resolve what happens to a signed-in user with no candidate profile.
- Define document types, size/format limits, storage, encryption, retention, and malware scanning.
- Define admin reviewer actions and rejection reasons.
- Persist profile/document/status locally for offline read only; server remains authoritative.
- Clear all candidate data on logout/account deletion.
- Add notification events for approval/rejection (delivery in Batch 6).

**Acceptance criteria**

- Candidate profile survives app restart and sign-out/sign-in.
- Upload shows real progress, handles cancel/network failure/retry, and never claims success without server confirmation.
- Approved/rejected/blocked statuses come from server data; debug controls are absent from release.
- Rejected candidate can resubmit with clear instructions.
- Blocked candidate sees reason, support path, and permitted actions.
- A signed-in but unapproved user cannot reach course content.
- Uploaded documents are not exposed publicly.

**Tests**

- Candidate repository hydration/persistence and logout clearing.
- Document upload state machine: select/upload/cancel/fail/retry/success.
- Approval/rejection/blocked rendering and route guards.
- Admin contract integration tests with a staging server.
- Visual/accessibility checks for long rejection reasons and upload errors.

### Batch 3 — Home, level, courses, and entitlements

**Why third:** The shell should bind to durable candidate data and per-course activation records, not local demo state.

**Scope**

- C1–C5 Home tabs — hydrate from candidate repository; no duplicate local truth.
- D1 dashboard — consolidate or clearly differentiate from Home tab 0.
- D2 learning history — server-synced recent/completed lectures.
- D3 My Level — server-assigned level; show activation status without confusion.
- D4 level library — server catalog and per-course locked/active/expired/revoked/suspended states.
- D5 module/course — server catalog, activation/expiry dates, lecture list, discussion/announcement links.
- Course activation confirmation state — explicit candidate-facing confirmation and notification type; no self-service activation.
- Embedded direct-route guards for module/lecture/player/quiz/discussion.

**Work remaining**

- Candidate/catalog/entitlement repositories replace in-memory data.
- Define refresh/poll/retry behavior for admin activation while the app is open.
- Reconcile level vs per-course entitlement copy so candidates understand both.
- Decide fate of `/dental/dashboard` vs Home tab 0; remove duplicated navigation.
- Remove debug activation from any release path.

**Acceptance criteria**

- Level alone never grants a course; each course requires an active record.
- Admin activation/expiry/revocation/suspension is reflected on next fetch/refresh and blocks direct routes.
- Activation and expiry are visible with clear time semantics.
- Locked, wrong-level, expired, revoked, suspended, pending, rejected, blocked, device-restricted states are distinct and actionable.
- No candidate self-activation UI exists.
- Home tabs share one source of truth and do not disagree.
- The catalog renders offline read-only state without falsely activating content.

**Tests**

- Repository-backed state hydration and cache invalidation.
- Direct-route tests for every dental destination and each denial reason.
- Activation/expiry/revocation refresh tests.
- Tab consistency and duplicate-dashboard removal tests.
- Visual checks for long course/level labels and empty states.

### Batch 4 — Learning, player, progress, and protection

**Why fourth:** Course access is meaningless without real content delivery and secure playback.

**Scope**

- E1 lecture overview — real lecture metadata/resources.
- E2 player + fullscreen — real player/HLS signed playback, seek, resume, quality, progress, fullscreen, all error states.
- E3 content-protection policy — keep honest policy; implement only technically supported native protections.
- G7 device status/reset request — server binding, current/mismatch/pending/reset states; support handoff.
- Progress sync and access revocation during playback.

**Work remaining**

- Define media pipeline, signed URL/manifest lifetime, CDN, and player package already permitted by stack.
- Implement native screen-capture/recording policy according to platform capability and approved policy; never claim more protection than exists.
- Persist resume position/completion server-side; reconcile offline progress.
- Stop playback immediately on session/entitlement/device revocation.
- Decide resource download policy.

**Acceptance criteria**

- Authorized active-course candidate can play a real lecture; unentitled/wrong-level/expired/revoked/suspended/blocked/device-denied cannot.
- Signed URL expiry is handled with refresh/retry, not a dead UI.
- Resume and completion persist across restart and devices (within policy).
- Revocation during playback stops playback and shows a clear reason.
- Network loss, processing, unavailable, expired, and playback errors are distinguishable.
- Fullscreen/orientation/controls work on iPhone and Android.
- Protection claims match verified platform behavior.
- No media URL/download is exposed that bypasses authorization.

**Tests**

- Playback authorization/entitlement/device integration tests.
- Progress persistence/conflict/offline tests.
- Revocation-during-playback and signed-URL-expiry tests.
- Native screen-capture policy tests where automation is possible; manual device matrix.
- Visual checks for player controls, error states, fullscreen, and accessibility.

### Batch 5 — Quizzes and results

**Why fifth:** Assessment must be official before results are presented as meaningful.

**Scope**

- F1 quiz — server questions, timing, attempt policy, lock/exhaustion, question navigator, submit confirmation.
- F2 result — server score, pass/fail, review policy, attempt history, retry/next eligibility.
- Embedded quiz states: locked, attempts exhausted, unanswered warning, connection loss, submission pending/failure, timer expiry.

**Work remaining**

- Define official question bank, correct-answer secrecy, timer, attempt limit, pass mark, review timing, and retake policy.
- Server-side scoring and durable attempt records.
- Decide whether review is immediate, after close, or prohibited.
- Add result notifications/links only after policy exists.

**Acceptance criteria**

- Candidate can start only an eligible official quiz.
- Timer and attempt caps match server policy; clock manipulation does not grant extra attempts.
- Answers submit once with idempotency and clear pending/failure handling.
- Score, pass/fail, and review visibility come from server data.
- Locked/exhausted states explain why and what happens next.
- Revoked course access blocks quiz start/submission.
- No local pass mark or debug question set is used in production.
- Retakes respect policy and history.

**Tests**

- Server contract for start/answer/submit/result.
- Attempt limit and lock tests.
- Network interruption, duplicate submit, timer expiry, late submission.
- Access/device/entitlement denial.
- Visual/accessibility checks for long questions/answers and result states.

### Batch 6 — Notifications, discussions, and announcements

**Why sixth:** These features depend on stable candidate/course events and server data.

**Scope**

- G1 Ask list, G2 composer, G3 detail/replies, G4 course conversation — real API, moderation, reports, pagination.
- G5 dental announcements, G6 detail — admin-published targeting and read state.
- G8 notification center, G9 notification detail — typed data, deep links, read sync.
- M5 notification settings — per-type/channel preferences, push permission states.
- Event types: approval/rejection/blocked, activation/expiry/revocation, new lecture, quiz result/attempt, device reset, announcement, support reply.

**Work remaining**

- Select push provider and token lifecycle; add permission-denied guidance.
- Define notification schema and exact deep-link destinations.
- Define moderation/report workflow and rate limits.
- Replace `ReminderPreferencesScreen` or explicitly supersede it; do not ship duplicate settings.
- Pagination/empty/error states.

**Acceptance criteria**

- Push and in-app notifications target the correct candidate/course and route safely.
- Read/unread sync across restarts/devices.
- Users can control supported notification types and understand OS-level denial.
- Discussions create real posts/replies; pending moderation is visible; reports create a real moderation record.
- Blocked/revoked/completed-course users cannot post where policy forbids.
- Announcements are admin-published, ordered, and open the correct detail.
- No static demo notification IDs remain in production.
- Contact/support reply notifications work if support is live.

**Tests**

- Notification payload/deep-link tests for every type.
- Push permission/denied/disabled and token refresh tests.
- Read-state sync.
- Discussion create/reply/report/moderation/access tests.
- Announcement targeting/pagination.
- Settings persistence and duplicate-screen removal.

### Batch 7 — Profile, settings, support, legal, and legacy retirement

**Why seventh:** Complete the remaining account/support/legal surfaces and intentionally shrink the product after the core journey is stable.

**Scope**

- H1 edit profile — real candidate/account sync.
- H2 account settings — single clear information architecture; remove duplicate links.
- H3/H4 legacy statistics/purchase history — remove or re-scope away from dental.
- H5 help, H6 FAQ, H7 contact support — approved content and real ticket delivery.
- M4 About Master key academy.
- M6 account deletion, only if product/legal approve.
- A9 legal copy and consent/version behavior.
- I1–I43 legacy production surfaces and J1–J3 debug surfaces — explicit disposition.
- Remove `CandidateCodeScreen`, duplicate dashboard/profile/settings, legacy reminder duplicate, unused auth-required path.

**Legacy disposition rule**

- **Remove** generic marketplace payment, enrollment, certificate, statistics, purchase history, and study surfaces unless product explicitly scopes them.
- **Migrate** only components/patterns that support the confirmed dental product.
- **Keep debug-only** scenario/catalog/showcase routes, excluded from release.
- **Handle deep links** deliberately; do not leave reachable legacy surfaces with misleading functionality.
- **Do not** present a demo certificate as accreditation or a demo purchase as dental entitlement.

**Work remaining**

- Approve Terms/Privacy/FAQ/About copy and consent requirements.
- Define support delivery (email/ticket), response expectation, and attachment/privacy policy.
- Define account deletion scope, re-authentication, retention, and confirmation.
- Decide fate of certificates/study tools/payments.
- Consolidate profile/settings links and navigation.

**Acceptance criteria**

- One settings information architecture; no duplicate/contradictory links.
- About shows app version/build and correct legal/support links.
- Support submission reaches the service and shows honest status.
- Legal copy is approved/versioned; consent is recorded if required.
- Account deletion meets policy and clears candidate/session data.
- No legacy marketplace screen is reachable in release unless explicitly approved.
- Debug routes are absent from release.
- Removed routes do not leave broken links or unsafe redirects.

**Tests**

- Support/legal/deletion contract and failure tests.
- Release-mode route test proving debug and retired routes are unavailable.
- Link/route integrity tests.
- Copy/version/consent tests.
- Visual checks for long legal copy, deletion warnings, and support states.

### Batch 8 — Global states, accessibility, RTL, and final QA

**Why last:** Global treatment and exhaustive visual/accessibility acceptance require stable screens and real data behavior. A minimal session/error foundation is already established in Batch 1.

**Scope**

- M1 global app/status surface: offline, network, 5xx, 401/session expired, 403, maintenance, retry/support.
- M2 update required/recommended and store handoff.
- M3 unknown route/404 recovery.
- Root error boundary, safe error mapping, consistent loading/empty/error states.
- Accessibility: semantics, labels, focus order, touch targets, contrast, color-independent statuses.
- RTL and Arabic content review; text scaling; small screens; keyboard behavior.
- iPhone/Android release-mode visual matrix for all non-retired screens.
- Performance/large-list checks; crash/error logging; release configuration.
- Final screen inventory reconciliation: every remaining surface has evidence and status.

**Work remaining**

- Wire `VersionUpdateService` with approved store IDs and mandatory policy.
- Add GoRouter `errorBuilder`; no framework fallback.
- Define maintenance/401 behavior and safe return route.
- Standardize error taxonomy above Dio; no raw exceptions.
- Add global offline handling without hiding actionable screen states.
- Run accessibility and RTL audits across auth, candidate, learning, quiz, community, settings, and support.
- Verify Android back button, app lifecycle, deep links, permissions, and secure storage on device.
- Correct native splash/brand and any remaining display-label truncation.

**Acceptance criteria**

- Offline, timeout, 5xx, 401, 403, maintenance, update, and unknown-route states are consistent, actionable, and tested.
- No infinite spinner or raw exception reaches the user.
- Session expiry preserves safe return intent without redirect loops.
- Optional vs mandatory update is correct; offline update check does not block app use unnecessarily.
- 404 recovery works from an external/deep link.
- All remaining screens pass iPhone and Android visual checks, RTL, 1.35× text, small screen, and keyboard where applicable.
- Critical icon-only controls have labels/semantics; quiz/player states are understandable without color alone.
- Release build excludes debug routes and demo-only controls.
- Final inventory contains zero unclassified surfaces; only explicit demo scope remains.

**Tests**

- Global state matrix: offline/401/403/5xx/timeout/maintenance/update/404.
- Router error/redirect/return-route tests.
- Accessibility semantics/focus/contrast checks.
- RTL/golden/screenshot suite for retained screens.
- Android/iOS release-mode smoke and regression.
- Release artifact check for debug/demo-only routes and toggles.

## 4. Cross-batch dependencies

| Dependency | Needed by | Cannot be faked in release |
|---|---|---|
| Auth/token/session contract | Batch 1 | Session validity, refresh, logout, 401 |
| Candidate record/API | Batch 2 | Approval, level, profile, persistence |
| Object storage/document review | Batch 2 | Upload/rejection/resubmission |
| Catalog and entitlement API | Batch 3 | Per-course activation and revocation |
| Admin activation workflow | Batch 3 | No self-activation, no debug substitute |
| Device authorization API | Batches 2–4 | One-device binding/reset |
| Media pipeline/signed playback | Batch 4 | Lecture delivery and protection |
| Progress API | Batch 4 | Resume/completion durability |
| Quiz service/policy | Batch 5 | Official attempts/results |
| Push provider/schema | Batch 6 | Notifications/settings |
| Moderation/support systems | Batches 6–7 | Discussion reports/support tickets |
| Legal/product policy | Batch 7 | Terms/privacy/deletion/About |
| Store/version/maintenance config | Batch 8 | Update/global error behavior |

## 5. Test and QA strategy by stage

| Stage | Required evidence |
|---|---|
| Contract | Repository/service tests against agreed schemas; fake and staging adapters; malformed/error cases |
| State | Bloc/Cubit tests for loading/success/failure, persistence/hydration, expiry/revocation, logout clearing |
| Navigation | Direct-route guards, deep links, return-to, 404, session expiry, duplicate/dead route checks |
| Widget | Every screen state: loading/empty/error/partial/long content/keyboard |
| Visual | Current iPhone + Android screenshots; 320 px, 390 px, large text, RTL, dark? (light-only product) |
| Accessibility | Semantics/labels/focus/touch target/contrast checks; screen reader spot checks |
| Release | Release-mode build; debug routes/demo controls absent; store/update behavior verified |
| Regression | Full analyzer/test suite + device smoke for each batch |

**Status promotion rule:** a screen may move to `COMPLETE` only when its intended data source is real or its demo boundary is explicitly approved, every required state is implemented, route guards are tested, and visual/accessibility evidence exists on both platforms. Widget rendering alone is not completion.

## 6. Recommended release phases

| Phase | Batches complete | Honest label |
|---|---|---|
| Current | none | Local interactive candidate demo |
| Internal Alpha | 1–3 | Backend-connected candidate onboarding/entitlement alpha |
| External Beta | 1–6 | Real learning, quiz, and communication beta |
| Release Candidate | 1–7 | Scope-locked product with legacy removed |
| Production | 1–8 | Candidate production release, subject to security/legal/store sign-off |

## 7. Definition of done

A screen is done only when:

1. Its real data source or approved demo boundary is explicit.
2. Loading, empty, success, failure, offline, permission, and access-denied states are defined.
3. Server authorization is enforced for sensitive actions.
4. Navigation/deep-link/return behavior is tested.
5. iPhone and Android visual acceptance exists on the current build.
6. RTL, large text, small screen, keyboard, and accessibility are checked where relevant.
7. Tests cover the primary and failure paths.
8. No debug route, fake confirmation, demo certificate, hardcoded code, or misleading production label remains.
9. The screen is reconciled in the inventory with evidence.

## 8. Major risks and mitigations

| Risk | Impact | Mitigation |
|---|---|---|
| API contract still undefined | Blocks Batches 1–6 | Make contract/error envelope the first dependency; freeze before screen integration |
| Trying to finish all 94 surfaces | Wasted effort on legacy UI | Scope-lock: retire 44 legacy production surfaces; focus on 6 missing + 45 incomplete |
| Admin activation not ready | Candidate cannot access courses | Treat admin contract as a Batch 3 dependency, not a late integration |
| Local state mistaken for production | False approval/access/security claims | Enforce demo labels and status promotion rule |
| Media/DRM scope creep | Delays learning delivery | Agree minimum signed playback/protection by platform; document limitations |
| Legal/support policy late | Blocks settings/account release | Start legal/support policy during Batch 2 |
| No Android device/emulator QA | Release defects | Add Android matrix before Beta |
| Visual acceptance deferred to end | Rework cascade | Batch acceptance includes screenshots, not only final Batch 8 |
| Push/notification complexity | Notification settings churn | Finalize types and deep links before building M5 |
| Legacy deep links | Users land in unrelated commerce | Explicit redirects/retirement; release route audit |

## 9. Out of scope for the candidate app

- Building the Laravel/Filament admin panel inside Flutter.
- Payment gateway implementation unless product explicitly returns it to scope.
- AWS/media pipeline provisioning from the app repository.
- Accredited certificate issuance.
- Candidate web/desktop parity.
- Firebase Auth migration; the existing custom-auth/Dio direction is preserved.
- Redesigning screens during this inventory/roadmap task.

## 10. Recommended first implementation batch

**Start with Batch 1: Authentication, onboarding, and session foundation.**

Current auth screens are real-client but `PARTIAL`, signup has not been visually revalidated, native splash branding is inconsistent, and session expiry/error behavior is absent. Batch 1 establishes the identity and failure model every later screen depends on. It also gives an immediate, verifiable improvement without building dependent candidate features on an unconfirmed backend.
