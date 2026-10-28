# Master key academy implementation master tracker

## Candidate screen completion update — 2026-10-26

The six formerly missing screens now have routed Flutter implementations: global app status (`/status/:issue`), update notice (`/update-required`), unknown route recovery (GoRouter `errorBuilder`), About (`/about`), notification settings (`/profile/notifications`), and account deletion request preparation (`/profile/delete-account`). About, notification settings and deletion are linked from account/support/notification navigation. Notification preferences persist locally and filter the demo notification center; account deletion remains a support request preparation flow and does **not** delete server data.

| Remaining dependency | Status |
|---|---|
| Server maintenance/error taxonomy and retry context | BACKEND_BLOCKED |
| Approved store IDs, minimum-version policy, store handoff | BACKEND_BLOCKED |
| Push provider and remote notification preferences | BACKEND_BLOCKED |
| Approved account deletion/retention policy and authenticated deletion API | BACKEND_BLOCKED |
| Approved legal, About and support copy | BACKEND_BLOCKED |
| Candidate approval, document upload, admin course activation and entitlement sync | BACKEND_BLOCKED |

The 45 previously `PARTIAL`/`UI_ONLY`/`MOCK` surfaces still require the API, admin, media, legal, and release dependencies documented in `MISSING_SCREENS_AND_GAPS.md`. A passing widget test does not change their production status.

Device mismatch/reset now opens the existing support composer with an appropriate prepared request; only an administrator and the future backend can actually reset device binding. Pending/blocked verification states also link to support.

Verification for this update: `flutter test` passes **83 tests**; `auth_layout_test.dart` was split to avoid a widget-test deadlock during live locale changes, retaining compact English/Arabic and expired-session coverage. Full `flutter analyze` found one style lint in the new deletion screen, which was corrected before final analysis.

Updated 2026-10-26. Confirmed rule: **level is classification; an active entitlement to each individual course is required for its lectures, quizzes and discussions.** This Flutter repository has no local proposal PDF, Laravel project, AWS configuration or `.git` directory. The explicit client requirements in the task govern this tracker.

Status meanings: **DONE** implemented and verified locally; **PARTIAL** implemented with known gaps; **MOCK** local simulation/UI only; **BLOCKED** requires an external project, contract or credentials; **TODO** not implemented.

| Requirement | Status | Evidence / next dependency |
|---|---|---|
| Individual candidate-course entitlement entity | DONE | `CourseEntitlement` records course ID, activation, optional expiry and active/expired/revoked/suspended status. |
| Multiple course activations per candidate | MOCK | `CandidateCubit` stores separate course records; debug-only scenario controls simulate administrator activation. |
| Level alone grants no course access | DONE | `canBrowseLevel` and `canAccessCourse` are distinct. Unsubscribed courses remain locked, including direct routes. |
| Expiration, revocation and suspension enforcement | DONE | Effective status checks guard module, lecture, player, quiz, Ask, conversation and state mutations; playback timer stops after access loss. |
| Course catalog locked/active states and dates | DONE | Level library and course details show entitlement status and activation/expiry dates. |
| Course-specific progress, quiz and discussions | DONE | Existing per-lecture/course local state now rejects writes without active course access; lists hide revoked content. |
| Manual subscription activation by an administrator | BLOCKED | Debug control is a demo only. Laravel admin workflow and payment-record policy are absent. |
| Backend-enforced entitlement and device authorization | BLOCKED | Requires Laravel API, session/role model and server-side tests. Flutter checks are not production security. |
| Candidate authentication and account flows | PARTIAL | Registration, email verification, login, password reset/change, session restore, profile update and route guards are implemented against an assumed custom API. Real backend, email delivery and secure-storage runtime remain unverified. |
| Single-device authorization | BLOCKED | The client persists an install ID and sends `X-Device-Id` / `X-Device-Platform`; the server must bind, enforce and document replacement/revocation. |
| Social sign-in | TODO | Google button reports unavailable; no OAuth provider is configured. |
| Candidate registration, verification and document upload | MOCK | Existing local UI; real identity verification, document upload and reviewer approval still need Laravel contracts. |
| Video playback and protected delivery | MOCK | Controls and failure states are simulated; S3, MediaConvert, CloudFront, signed access and native capture policy are absent. |
| Quizzes, scores and attempt history | MOCK | Deterministic local questions/scoring; server must deliver and score official attempts. |
| Lecture Ask, course conversation, notifications | MOCK | Local state only; API persistence, moderation and push delivery are absent. |
| Candidate web platform | BLOCKED | No candidate web project or shared API contract in this workspace. |
| Laravel backend and Filament administration | BLOCKED | No `artisan` or `composer.json` project is present. |
| AWS video infrastructure | BLOCKED | No approved AWS account/configuration or deploy authorization. Optional full DRM remains out of scope. |
| Mobile targeted analysis and tests | DONE | `flutter analyze`: no issues; `flutter test`: 58 passed after authentication work. |
| Android/iOS build after entitlement/auth changes | DONE | Android debug APK built earlier; iOS simulator debug build succeeded after authentication changes. Inner screens are covered by widgets, not all visually captured on device. |
| Source-control commit | BLOCKED | This directory has no `.git`; no commit can be created here without initializing or receiving a repository. |

## Phase 1 verification

`test/dental_candidate_test.dart` covers no entitlement, multiple courses, activation dates, expiry, revoked/suspended status, device restriction and rejected protected writes. `test/dental_course_access_navigation_test.dart` covers direct module, lecture, player, quiz, Ask and conversation routes plus revocation while a player route is open. Existing Dental journeys were updated to activate only their required course.

## Phase 2 verification

Authentication client flows are covered by `test/auth_repository_test.dart`, `test/auth_bloc_test.dart`, `test/session_bloc_test.dart`, `test/auth_validators_test.dart`, `test/auth_gate_test.dart` and `test/route_access_test.dart`. The full suite passes at 58 tests; full analyzer is clean; the iOS simulator debug build succeeds. Backend endpoints, email delivery, universal links, single-device enforcement and server entitlements remain blocked on external contracts.

## Next independent mobile work

Confirm the custom auth API contract, then verify token expiry/refresh, secure-storage behavior on devices, verification/reset deep links and server-enforced device binding. Add a backend-facing entitlement repository when the Laravel response schema is agreed, then wire server-authoritative playback/quiz requests. Keep production administrative activation outside the candidate app. Visually verify locked-course UI on physical devices.
