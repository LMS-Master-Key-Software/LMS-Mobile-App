# Master key academy — Master Screen Inventory

**Implementation update (2026-10-26):** The six screens listed as missing in this baseline audit are now routed Flutter screens. See `IMPLEMENTATION_MASTER_TRACKER.md` for their current local scope and backend blockers. Counts below describe the original audit snapshot and have not been silently reclassified as production-complete.

**Inventory-only audit.** No screens, routes, dependencies, business logic, or backend contracts were changed.
**Audited:** 2026-10-26
**Repository:** `/Users/p/flutterapps/cources`
**Product name:** `Master key academy`

## 1. Audit basis

Evidence used, in priority order:

1. `lib/src/routing/app_router.dart` and `lib/src/routing/app_routes.dart`.
2. Screen classes and state widgets under `lib/src/features/**/presentation/`.
3. Existing screen-linked state, gates, and models (`CandidateCubit`, `CourseBloc`, `LearningBloc`, `SessionBloc`, `AuthGate`, `DentalAccessGate`).
4. Automated tests under `test/`.
5. Existing docs: `AUTH_IMPLEMENTATION_REPORT.md`, `FIGMA_SCREEN_INVENTORY.md`, `IMPLEMENTATION_MASTER_TRACKER.md`, `UI_IMPLEMENTATION_REPORT.md`.
6. Current device evidence: iPhone 16 Pro simulator (iOS 18.3, UUID `D591529C-4F91-405C-83B7-038484B5AF4F`) and current screenshots.

No proposal PDF, requirements PDF, Figma update, Laravel project, admin panel, or authoritative API contract was found in this workspace. Existing docs contain stale route/test counts (82/83 routes, 27/58 tests); this audit uses the current code and current 66-test suite.

### Counting rules

- One unique screen class = one row. A class that serves two named routes is counted once and both paths are listed.
- The routed `HomePage` shell is represented by its five tab surfaces, adding four surfaces beyond the routed shell.
- The native launch screen is counted as one user-facing launch surface because it is what the user sees before Flutter starts.
- Debug-only screens are counted separately from customer-facing production screens.
- Missing counts include only **standalone missing surfaces**. Missing states that belong inside an existing screen are recorded in the gap report and are not inflated into new screens.
- `PASS` visual means a human checked the current build. Widget tests alone are recorded as automated coverage, not visual acceptance.
- Status describes implementation/readiness, not visual acceptance. A `COMPLETE` screen may still be unverified on the current simulator.

## 2. Executive summary

| Metric | Count |
|---|---:|
| Registered GoRoute path entries | **92** |
| Unique routed screen classes | **89** |
| Debug-only routed classes | **3** |
| Production routed classes | **86** |
| Route aliases sharing one class | **3** |
| Additional Home tab surfaces beyond the routed `HomePage` shell | **4** |
| Native launch surfaces | **1** |
| Existing customer-facing production screen surfaces | **91** |
| Existing unique screen surfaces including debug | **94** |
| Confirmed missing standalone customer-facing screens | **6** |
| Audited production requirement surfaces (existing 91 + missing 6) | **97** |
| Audited surfaces including debug screens | **100** |
| Manually viewed current surfaces | **3** (2 accepted, 1 rejected for brand mismatch) |
| Existing surfaces needing completion/fixes (`PARTIAL` + `UI_ONLY` + `MOCK`) | **45** |
| Existing legacy surfaces | **47** (44 production + 3 debug) |
| Existing screens with required API/backend integration | **38** |
| Additional screen requiring push/notification infrastructure | **1** (`ReminderPreferences`) |

### Status reconciliation

| Status | Existing (94) | Production (91) | Meaning in this report |
|---|---:|---:|---|
| `COMPLETE` | **2** | **2** | Intended local flow is implemented and covered by meaningful tests; no known structural gap. |
| `PARTIAL` | **10** | **10** | Production-intended flow exists but has unverified backend/runtime behavior or a known missing state. |
| `UI_ONLY` | **5** | **5** | Polished or intentional static surface with no production data/behavior. |
| `MOCK` | **30** | **30** | Interactive local demo; production data/authorization/media/backend missing. |
| `LEGACY` | **47** | **44** | Template/marketplace/study surface unrelated or secondary to the confirmed candidate journey; keep/remove decision required. |
| `BROKEN` | **0** | **0** | No existing route confirmed broken in normal app use. |
| `BLOCKED` | **0** | **0** | No screen implementation is fully blocked; backend contracts block production completion, not UI existence. |
| **Total** | **94** | **91** | 3 debug screens excluded from the production column. |

The status totals reconcile to 94. Debug-only screens account for the 3-surface difference between production and all existing surfaces.

Backend integration count: **30 `MOCK` screens + 8 of the 10 `PARTIAL` screens** (the 6 auth screens plus edit profile and account settings) = **38**. `AuthRequired` needs no API; `ReminderPreferences` needs a push/notification service rather than a conventional screen API.

### Visual verification summary

| Visual QA | Count | Screens |
|---|---:|---|
| `PASS` | **2** | Flutter splash, login |
| `FAIL` | **1** | Native launch splash — placeholder `DF` logo conflicts with the `Master key academy` brand and current app icon |
| `NOT_TESTED` | **91** | All remaining existing surfaces |

Only **3 of 94** existing surfaces have current-build human visual evidence. Widget tests render more screens, but that is not equivalent to visual acceptance on a device.

### Route alias reconciliation

| Screen class | Route paths | Counted as |
|---|---|---:|
| `LegalDocumentScreen` | `/legal/terms`, `/legal/privacy` | 1 screen |
| `DentalPlayerScreen` | `/dental/module/:module/lecture/:lecture/player`, `/dental/module/:module/lecture/:lecture/fullscreen` | 1 screen |
| `QuestionListScreen` | `/study/saved-questions`, `/study/wrong-answers` | 1 screen |

## 3. Screen inventory

Source paths are relative to `lib/src/features/` unless shown otherwise. Visual/Nav/Functional values are `PASS`, `PARTIAL`, `FAIL`, or `NOT_TESTED`. Backend values: `REAL`, `MIXED`, `MOCK`, `LOCAL`, `NONE`. Test values: `COVERED`, `PARTIAL`, `NONE`.

### 3.1 Launch, authentication, onboarding, and legal — 11 surfaces

| ID | Category | Screen | Route(s) | Source class / file | Status | Visual | Nav | Functional | Backend | Tests | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| A1 | Launch | Native launch splash | Platform launch (not a GoRoute) | `android/app/src/main/res/drawable*/launch_background.xml`; `ios/Runner/Base.lproj/LaunchScreen.storyboard` | `PARTIAL` | `FAIL` | `PASS` | `PASS` | `NONE` | `NONE` | Renders on launch, but still uses the placeholder `DF` logo. Brand mismatch with `Master key academy` and the current app icon. |
| A2 | Launch | Flutter splash / startup resolver | `/splash` | `splash/screens/splash_screen.dart:17` | `COMPLETE` | `PASS` | `PASS` | `PASS` | `NONE` | `PARTIAL` | Animated brand splash, native-splash removal, onboarding/session/candidate startup destination. Checked on the iPhone simulator. |
| A3 | Onboarding | First-launch onboarding | `/onboarding` (`?replay=1&from=…`) | `onboarding/screens/onboarding_page.dart:13` | `COMPLETE` | `NOT_TESTED` | `PASS` | `PASS` | `NONE` | `COVERED` | Three slides, skip/replay, completion persistence, RTL, 320 px, and large-text coverage in widget tests. Current build not human-rechecked. |
| A4 | Auth | Sign in | `/login` (`?from=…`) | `auth/screens/login_screen.dart:7` | `PARTIAL` | `PASS` | `PARTIAL` | `PARTIAL` | `REAL` | `PARTIAL` | Screen visually checked. Real backend login/session behavior is not end-to-end verified on device. |
| A5 | Auth | Sign up | `/signup` | `auth/screens/signup_screen.dart:11` | `PARTIAL` | `NOT_TESTED` | `PARTIAL` | `PARTIAL` | `REAL` | `PARTIAL` | Responsive pinned header, validated fields, one-device acknowledgment, Google-unavailable state. Prior clipping/contrast fixes are in source but not revalidated visually. |
| A6 | Auth | Forgot password | `/forgot-password` | `auth/screens/forgot_password_screen.dart:9` | `PARTIAL` | `NOT_TESTED` | `PARTIAL` | `PARTIAL` | `REAL` | `PARTIAL` | Email submission path exists; delivery and deep-link reset are unverified. |
| A7 | Auth | Verify email / OTP | `/verify-email` (`email`, `token`, `from`) | `auth/screens/verify_email_screen.dart:12` | `PARTIAL` | `NOT_TESTED` | `PARTIAL` | `PARTIAL` | `REAL` | `PARTIAL` | Email verification, token entry, resend, unverified-session routing. No real email/token round-trip on device. |
| A8 | Auth | Reset password | `/reset-password` (`email`, `token`) | `auth/screens/reset_password_screen.dart:8` | `PARTIAL` | `NOT_TESTED` | `PARTIAL` | `PARTIAL` | `REAL` | `PARTIAL` | Token-based form exists; backend completion and deep-link entry unverified. |
| A9 | Legal | Terms / Privacy document | `/legal/terms`, `/legal/privacy` | `auth/screens/legal_document_screen.dart:5` | `UI_ONLY` | `NOT_TESTED` | `PARTIAL` | `PARTIAL` | `NONE` | `NONE` | One screen, two routes. Copy is demo/placeholder and must be replaced with approved legal text. |
| A10 | Auth | Change password | `/profile/change-password` | `auth/screens/change_password_screen.dart:8` | `PARTIAL` | `NOT_TESTED` | `PARTIAL` | `PARTIAL` | `REAL` | `PARTIAL` | Protected route. Real API and device runtime unverified. |
| A11 | Auth | Auth required prompt | `/auth-required` | `profile/screens/profile_screens.dart:233` | `PARTIAL` | `NOT_TESTED` | `PARTIAL` | `PARTIAL` | `NONE` | `PARTIAL` | Legacy prompt with sign-in/continue-guest actions; route-policy tests cover gates, not this screen’s actions. |

### 3.2 Candidate verification and approval — 6 surfaces

| ID | Category | Screen | Route(s) | Source class / file | Status | Visual | Nav | Functional | Backend | Tests | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| B1 | Candidate | Candidate welcome / consent | `/dental/welcome` | `dental/screens/candidate_screens.dart:8` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | One-device acknowledgment, entry to demo, explicit demo notice, sign-in/sign-up links. |
| B2 | Candidate | Verification-code demo | `/dental/code-demo` | `dental/screens/candidate_screens.dart:64` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Hardcoded demo code `123456`; overlaps real email verification. Should be retired or merged. |
| B3 | Candidate | Candidate profile form | `/dental/profile` | `dental/screens/candidate_screens.dart:103` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Validated name/email; optional phone/education; unregistered guard. Local state only. |
| B4 | Candidate | Profile review | `/dental/profile/review` | `dental/screens/candidate_screens.dart:184` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Review/edit/continue; local state only. |
| B5 | Candidate | Document verification | `/dental/document` | `dental/screens/candidate_screens.dart:220` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Local filename picker, sample files, simulated progress/error/retry. No upload, storage, malware scan, or reviewer. |
| B6 | Candidate | Verification status | `/dental/verification` | `dental/screens/candidate_screens.dart:363` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Covers unregistered, incomplete, not submitted, uploading, pending, approved, rejected, blocked. Blocked has no support action and debug controls are used for approval. |

### 3.3 Home tabs — 5 surfaces

These replace the routed `HomePage` shell for surface counting (one routed shell + four additional tab surfaces).

| ID | Category | Screen | Route(s) | Source class / file | Status | Visual | Nav | Functional | Backend | Tests | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| C1 | Home | Dental dashboard tab | `/` (tab 0) | `home/screens/dental_home_tabs.dart:8` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Candidate greeting, verification, level, progress, recent lecture, quiz shortcut, announcements, notifications. |
| C2 | Home | My Level tab | `/` (tab 1) | `home/screens/dental_home_tabs.dart:74` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Assigned-level catalog with per-course status. |
| C3 | Home | My Learning tab | `/` (tab 2) | `home/screens/dental_home_tabs.dart:107` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Progress, recent/completed lectures, quiz-attempt history. |
| C4 | Home | Discussions tab | `/` (tab 3) | `home/screens/dental_home_tabs.dart:154` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Lecture Ask and course conversation entry points. |
| C5 | Home | Candidate profile tab | `/` (tab 4) | `home/screens/dental_home_tabs.dart:187` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Profile, edit, verification, document, level, device, settings, notifications, help. |

### 3.4 Dental core navigation, level, and courses — 5 surfaces

| ID | Category | Screen | Route(s) | Source class / file | Status | Visual | Nav | Functional | Backend | Tests | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| D1 | Dental | Candidate dashboard | `/dental/dashboard` | `dental/screens/level_screens.dart:8` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Duplicates much of the Home dashboard tab. No activation state shown to candidate. |
| D2 | Dental | Learning history | `/dental/learning-history` | `dental/screens/level_screens.dart:81` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Recent/completed lectures and resume positions; local only. |
| D3 | Dental | My Level | `/dental/my-level` | `dental/screens/level_screens.dart:154` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `COVERED` | Unassigned and approved states. Levels classify; individual course activation still required. |
| D4 | Dental | Level library | `/dental/level/:level` | `dental/screens/level_screens.dart:185` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Level-gated course list with locked/active/expired/revoked/suspended labels. |
| D5 | Dental | Dental module / course | `/dental/module/:id` | `dental/screens/level_screens.dart:232` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Course description, activation/expiry dates, lecture list, conversation, announcements. Direct route guarded by level + entitlement. |

### 3.5 Dental learning, player, and protection — 3 surfaces

| ID | Category | Screen | Route(s) | Source class / file | Status | Visual | Nav | Functional | Backend | Tests | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| E1 | Learning | Lecture overview | `/dental/module/:module/lecture/:lecture` | `dental/screens/lecture_screens.dart:8` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Summary, completion label, player/quiz/Ask entries, empty resources state. |
| E2 | Learning | Dental video player | `/dental/module/:module/lecture/:lecture/player`, `…/fullscreen` | `dental/screens/lecture_screens.dart:72` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | One class, two routes. Simulated timeline/seek/resume/quality/fullscreen and demo failure modes; no real stream, signed URL, DRM, or native capture protection. |
| E3 | Protection | Content protection policy | `/dental/content-protection` | `dental/screens/dental_account_screen.dart:46` | `UI_ONLY` | `NOT_TESTED` | `PARTIAL` | `PARTIAL` | `NONE` | `NONE` | Communicates level/device/recording policy. It does not enforce screen capture or recording. |

### 3.6 Dental quizzes — 2 surfaces

| ID | Category | Screen | Route(s) | Source class / file | Status | Visual | Nav | Functional | Backend | Tests | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| F1 | Quiz | Lecture quiz | `/dental/module/:module/lecture/:lecture/quiz` | `dental/screens/dental_quiz_screen.dart:8` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Start/history, two local questions, unanswered warning, submit confirmation, access gate. No official bank, timer, attempt cap, lock, or question navigator. |
| F2 | Quiz | Quiz result | `/dental/module/:module/lecture/:lecture/quiz/result` | `dental/screens/dental_quiz_screen.dart:129` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Score, pass/fail, answer review, retry. Local/demo pass mark and unlimited attempts. |

### 3.7 Dental community, device, announcements, and notifications — 9 surfaces

| ID | Category | Screen | Route(s) | Source class / file | Status | Visual | Nav | Functional | Backend | Tests | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| G1 | Community | Lecture Ask thread list | `/dental/module/:module/lecture/:lecture/ask` | `dental/screens/dental_community_screen.dart:7` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Sample thread and local questions, moderation-pending label, access gate. |
| G2 | Community | Ask question / reply composer | `/dental/module/:module/lecture/:lecture/ask/compose` | `dental/screens/dental_community_screen.dart:115` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `PARTIAL` | Local draft saved in memory; no server or moderation submission. |
| G3 | Community | Question detail / replies | `/dental/module/:module/lecture/:lecture/ask/:post` | `dental/screens/dental_community_screen.dart:53` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `PARTIAL` | Replies and report action are local only. |
| G4 | Community | Course conversation | `/dental/module/:id/conversation` | `dental/screens/dental_community_screen.dart:177` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `PARTIAL` | Separate course-wide local chat; report action is a toast only. |
| G5 | Announcement | Dental announcements | `/dental/announcements` | `dental/screens/dental_account_screen.dart:70` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | One demo announcement. No admin publishing or unread state. |
| G6 | Announcement | Dental announcement detail | `/dental/announcements/:id` | `dental/screens/dental_account_screen.dart:86` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Only the `welcome` ID is populated; other IDs show unavailable. |
| G7 | Device | Device information | `/dental/device` | `dental/screens/dental_account_screen.dart:5` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PARTIAL` | `MOCK` | `NONE` | Current/mismatch/reset-required/restored states. No change request, reset confirmation, or server binding. |
| G8 | Notification | Notifications center | `/notifications` | `home/screens/notifications_screen.dart:5` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Verification/lecture/sample notifications; read state in memory. No pagination, filtering, push, or settings. |
| G9 | Notification | Notification detail | `/notifications/:id` | `home/screens/notifications_screen.dart:64` | `MOCK` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Static IDs and deep-link actions; content is demo. |

### 3.8 Profile, account, support, and study preferences — 7 surfaces

| ID | Category | Screen | Route(s) | Source class / file | Status | Visual | Nav | Functional | Backend | Tests | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| H1 | Account | Edit profile | `/profile/edit` | `profile/screens/profile_screens.dart:12` | `PARTIAL` | `NOT_TESTED` | `PARTIAL` | `PARTIAL` | `REAL` | `NONE` | Display-name update through auth API when signed in; local fallback for demo. Runtime unverified. |
| H2 | Account | Account settings | `/profile/settings` | `profile/screens/profile_screens.dart:111` | `PARTIAL` | `NOT_TESTED` | `PARTIAL` | `PARTIAL` | `MIXED` | `NONE` | Real session identity plus links. No About, notification settings, account deletion, or clear blocked-account support. Duplicates several profile-tab links. |
| H3 | Account | Learning statistics | `/profile/statistics` | `profile/screens/profile_screens.dart:254` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Marketplace-era metrics; not aligned to candidate dental entitlements. |
| H4 | Account | Purchase history | `/profile/purchases` | `profile/screens/profile_screens.dart:285` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Demo marketplace purchases; not the dental activation model. |
| H5 | Support | Help and support hub | `/support` | `profile/screens/profile_screens.dart:315` | `UI_ONLY` | `NOT_TESTED` | `PARTIAL` | `PASS` | `NONE` | `NONE` | Links only to FAQ and contact; no ticket status or knowledge base. |
| H6 | Support | FAQ | `/support/faq` | `profile/screens/profile_screens.dart:333` | `UI_ONLY` | `NOT_TESTED` | `PARTIAL` | `PASS` | `NONE` | `NONE` | Static approved/device/video FAQ content. Needs product/legal review. |
| H7 | Support | Contact support | `/support/contact` | `profile/screens/profile_screens.dart:352` | `MOCK` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local form and fake submitted state; no support backend, email, ticket, or reply. |

### 3.9 Legacy marketplace, learning, study tools, and secondary flows — 43 surfaces

All rows in this section except `I42` are `LEGACY`: they remain registered and can be deep-linked, but are not part of the confirmed candidate journey. Most are retained from the generic medical-template marketplace. They must be kept, migrated, or removed deliberately; they should not be silently presented as dental features.

| ID | Category | Screen | Route(s) | Source class / file | Status | Visual | Nav | Functional | Backend | Tests | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| I1 | Legacy | Course detail | `/course/:id` | `courses/screens/course_detail_screen.dart:6` | `LEGACY` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Generic medical marketplace course overview. |
| I2 | Legacy | My Learning | `/my-learning` | `learning/screens/learning_screens.dart:16` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Marketplace enrollment/progress; protected by `AuthGate`. |
| I3 | Legacy | Curriculum | `/course/:id/curriculum` | `learning/screens/learning_screens.dart:77` | `LEGACY` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Sequential lesson unlocking and demo certificate entry. |
| I4 | Legacy | Checkout | `/course/:id/checkout` | `learning/screens/checkout_screens.dart:15` | `LEGACY` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Free enrollment or demo payment. Not a dental activation path. |
| I5 | Legacy | Demo payment method | `/course/:id/payment/method` | `learning/screens/checkout_screens.dart:90` | `LEGACY` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Deterministic success/failure/cancel selection. |
| I6 | Legacy | Demo payment processing | `/course/:id/payment/processing/:outcome` | `learning/screens/checkout_screens.dart:141` | `LEGACY` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Simulated processing. |
| I7 | Legacy | Demo payment result | `/course/:id/payment/result` | `learning/screens/checkout_screens.dart:186` | `LEGACY` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Success/failure/cancel/already-purchased outcomes. |
| I8 | Legacy | Marketplace lesson | `/course/:id/lesson/:lesson` | `learning/screens/learning_screens.dart:150` | `LEGACY` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Video/document/case placeholder, notes, bookmark, completion. |
| I9 | Legacy | Quiz instructions | `/course/:id/quiz/instructions` | `learning/screens/quiz_screens.dart:7` | `LEGACY` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Generic quiz rules. |
| I10 | Legacy | Marketplace quiz | `/course/:id/quiz/questions` | `learning/screens/quiz_screens.dart:48` | `LEGACY` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Deterministic mock questions. |
| I11 | Legacy | Marketplace quiz result | `/course/:id/quiz/result` | `learning/screens/quiz_screens.dart:184` | `LEGACY` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Pass/fail and review/retry. |
| I12 | Legacy | Marketplace quiz review | `/course/:id/quiz/review` | `learning/screens/quiz_screens.dart:227` | `LEGACY` | `NOT_TESTED` | `PASS` | `PASS` (demo) | `MOCK` | `COVERED` | Answer review. |
| I13 | Legacy | My certificates | `/certificates` | `learning/screens/certificate_screens.dart:9` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Protected marketplace certificate list. |
| I14 | Legacy | Demo certificate | `/course/:id/certificate` | `learning/screens/certificate_screens.dart:44` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `LOCAL` | `PARTIAL` | Saves/copies a demo text file; not an accredited PDF credential. |
| I15 | Legacy | Advanced filters | `/courses/filters` | `courses/screens/advanced_filters_screen.dart:5` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Category/price/rating filters for the old catalog. |
| I16 | Legacy | Specialty explore | `/specialties` | `study/screens/course_extensions_screen.dart:15` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Secondary study-wave surface. |
| I17 | Legacy | Specialty overview | `/specialties/:category` | `study/screens/course_extensions_screen.dart:39` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Secondary study-wave surface. |
| I18 | Legacy | Instructor profile | `/course/:id/instructor` | `study/screens/course_extensions_screen.dart:80` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Demo instructor content. |
| I19 | Legacy | Detailed syllabus | `/course/:id/syllabus` | `study/screens/course_extensions_screen.dart:124` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Demo syllabus. |
| I20 | Legacy | Course resources | `/course/:id/resources` | `study/screens/course_extensions_screen.dart:157` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Demo resource list. |
| I21 | Legacy | Lesson notes | `/course/:id/lesson/:lesson/notes` | `study/screens/course_extensions_screen.dart:190` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `LOCAL` | `NONE` | Local notes only. |
| I22 | Legacy | Bookmarked lessons | `/study/bookmarked-lessons` | `study/screens/course_extensions_screen.dart:250` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `LOCAL` | `NONE` | Local bookmark state. |
| I23 | Legacy | Study tools hub | `/study/tools` | `study/screens/study_tools_screen.dart:8` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Hub for optional study-wave tools. |
| I24 | Legacy | Question bank | `/study/questions` | `study/screens/study_tools_screen.dart:48` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local mock questions. |
| I25 | Legacy | Practice | `/study/practice/:id` | `study/screens/study_tools_screen.dart:106` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local practice flow. |
| I26 | Legacy | Practice result | `/study/practice/:id/result` | `study/screens/study_tools_screen.dart:182` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local practice result. |
| I27 | Legacy | Saved / wrong questions | `/study/saved-questions`, `/study/wrong-answers` | `study/screens/study_tools_screen.dart:214` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `LOCAL` | `NONE` | One class, two routes. |
| I28 | Legacy | Flashcard decks | `/study/flashcards` | `study/screens/study_tools_screen.dart:270` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local decks. |
| I29 | Legacy | Flashcard study | `/study/flashcards/:id` | `study/screens/study_tools_screen.dart:292` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local study flow. |
| I30 | Legacy | Flashcard result | `/study/flashcards/:id/result` | `study/screens/study_tools_screen.dart:362` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local result. |
| I31 | Legacy | Student dashboard | `/student/dashboard` | `study/screens/student_hub_screen.dart:8` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Secondary hub with weekly goal demo. |
| I32 | Legacy | Learning goals | `/student/goals` | `study/screens/student_hub_screen.dart:81` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local goal demo. |
| I33 | Legacy | Study schedule | `/student/schedule` | `study/screens/student_hub_screen.dart:111` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local schedule demo. |
| I34 | Legacy | Recent courses | `/student/recent` | `study/screens/student_hub_screen.dart:174` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local recent list. |
| I35 | Legacy | Exam center | `/student/exams` | `study/screens/student_hub_screen.dart:198` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Demo exams. |
| I36 | Legacy | Exam performance | `/student/exams/:id/performance` | `study/screens/student_hub_screen.dart:236` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Demo performance. |
| I37 | Legacy | Overall performance | `/student/performance` | `study/screens/student_hub_screen.dart:283` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Demo performance. |
| I38 | Legacy | Achievements | `/student/achievements` | `study/screens/student_hub_screen.dart:321` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Demo achievements. |
| I39 | Legacy | Course announcements | `/course/:id/announcements` | `study/screens/community_screen.dart:6` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Empty marketplace announcement state. |
| I40 | Legacy | Course discussion | `/course/:id/discussion` | `study/screens/community_screen.dart:26` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local marketplace discussion. |
| I41 | Legacy | Ask instructor | `/course/:id/ask` | `study/screens/community_screen.dart:58` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local draft only. |
| I42 | Preference | Reminder preferences | `/student/reminders` | `study/screens/community_screen.dart:99` | `UI_ONLY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `LOCAL` | `NONE` | One local study-reminder switch. Not a full notification-settings surface; link scheduling exists but no push. |
| I43 | Legacy | Feedback | `/support/feedback` | `study/screens/community_screen.dart:119` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `NONE` | Local feedback demo; not linked from the current profile flow. |

### 3.10 Debug-only surfaces — 3 surfaces

| ID | Category | Screen | Route(s) | Source class / file | Status | Visual | Nav | Functional | Backend | Tests | Notes |
|---|---|---|---|---|---|---|---|---|---|---|---|
| J1 | Debug | Legacy catalog | `/debug/legacy-catalog` | `home/screens/home_page.dart:42` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `MOCK` | `PARTIAL` | `kDebugMode` only. Five legacy marketplace tabs; used by regression tests. Not reachable in release. |
| J2 | Debug | Dental scenario picker | `/debug/dental-scenarios` | `dental/screens/candidate_screens.dart:447` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` (demo) | `NONE` | `NONE` | `kDebugMode` only. Simulates approval/level/device/course revocation. Must never substitute for admin. |
| J3 | Debug | UI showcase | `/debug/ui-showcase` | `shared/widgets/ui/ui_showcase_screen.dart` | `LEGACY` | `NOT_TESTED` | `PARTIAL` | `PASS` | `NONE` | `NONE` | `kDebugMode` only component gallery. Not a customer screen. |

## 4. Embedded states not counted as separate screens

These are required experience states that belong inside existing surfaces; they are gaps, not new screen counts:

| Embedded state/feature | Existing host | Current evidence | Required completion |
|---|---|---|---|
| Account blocked | `VerificationStatusScreen` | Blocked status exists with title/body | Add support/reset action, clear policy, and server status; no duplicate screen needed |
| Application approved/rejected | `VerificationStatusScreen` | Both states render; rejection reason shown | Server-driven status, notification, resubmission rules |
| Document upload progress/error/retry | `DocumentVerificationScreen` | Simulated 0–100%, failure, retry | Real multipart upload, progress, cancellation, validation, scan result |
| My documents / replacement | `VerificationStatusScreen` | Selected filename shown | Document metadata, replace/delete, review status |
| Course activation confirmation | `MyLevelScreen`, `LevelLibraryScreen`, `DentalModuleScreen` | Activation notice/date only; activation only via debug | Admin-confirmed activation state, confirmation surface/toast, notification |
| Device change request/pending | `DeviceInfoScreen` | Status explanation/support only | Request, pending, admin reset, audit, server binding |
| Quiz locked / attempts exhausted | `DentalQuizScreen`, `DentalAccessGate` | Access gates and unlimited demo retries | Server attempt policy, lock reason, next eligibility |
| Quiz question navigator | `DentalQuizScreen` | Previous/next only | Jump-to-question grid or equivalent, answered/unanswered state |
| Official quiz timer/results | `DentalQuizScreen` / result | No dental timer; local scoring | Server-delivered timing, submission, scoring, pass mark |
| Session expired / unauthorized | `AuthGate` | Redirects only unauthenticated/unverified; no expired state | Global session-expired/401 behavior and safe return path |
| Global offline/network/server/maintenance | None | `runTask` shows a toast; no root-level surface | One global status surface with retry/exit/support |
| Update required | `VersionUpdateService` | Service exists but is not wired at startup | Blocking optional/mandatory update surface |
| Unknown route | `GoRouter` | No `errorBuilder` | 404/unknown-route surface with safe recovery |
| Notification types/settings/deep links | `NotificationsScreen` | Four demo items and read state | Typed payloads, preferences, push, deep-link handling |
| Google sign-in | `SignupScreen` | Button reports unavailable | OAuth provider/contract or remove the affordance |
| About / legal / account deletion | Account settings | No About or deletion; legal copy demo | About surface, approved legal text, deletion policy/flow |

## 5. Readiness findings

### 5.1 What is genuinely strong

- The 5-tab candidate shell and its local demo journey are coherent, navigable, and covered by meaningful tests.
- Level and per-course entitlement checks are separated correctly in `CandidateState`, `DentalAccessGate`, and route-level guards. Direct protected dental routes reject wrong-level/unentitled access.
- Course expiry, revocation, suspension, device restrictions, and revocation during playback are represented and tested locally.
- The app uses a consistent `MedicalScreen`/`MedicalPanel` language and design tokens for most product screens.
- The current 22 test files and 66 passing tests cover onboarding, auth state, access gates, candidate verification, entitlement navigation, media navigation, quiz, notifications, and legacy journeys.
- Authentication screens have real client wiring; secure storage/device headers are present in the auth stack.

### 5.2 What the counts hide

- **Candidate state is an in-memory demo.** `CandidateCubit` state (profile, documents, approval, level, entitlements, progress, quiz attempts, discussions, notifications) resets on app restart and is not backed by a repository or API.
- **The real signed-in user and candidate domain are disconnected.** A successful signup/login creates a server session, but approval, level, documents, and entitlements are driven by local candidate demo state.
- **Manual admin activation is not product-ready.** The only way to activate a course is the debug scenario picker; production users have no activation control or admin-sync path.
- **All dental video is simulated.** There is no stream, signed URL, DRM, HLS, download policy, watermark, screenshot blocking, or server playback authorization.
- **All dental quiz content is local.** No official question bank, server scoring, timer policy, attempt cap, or result persistence.
- **Discussions, reports, announcements, notifications, and support are local.** Nothing reaches Laravel or a moderation/push service.
- **Single-device policy is UI and local state.** No server binding, reset request, or audit exists.
- **Security is not server-authoritative.** The client’s access checks are useful UX guards but not production entitlement or media security.
- **The production route graph still contains 44 legacy marketplace/study surfaces** that are unrelated to the candidate journey and may be reachable by deep link.
- **No global error/session/offline/404/update architecture exists.** There is no router `errorBuilder`; `VersionUpdateService` is unwired; network failure is a toast from `runTask`.
- **Only 3 screens have current manual visual evidence.** Most screens are tested in widgets but not visually accepted on a device, Android, RTL, or large text.

### 5.3 Current manual evidence

Current screenshots/device checks:

- Native launch splash: placeholder `DF` logo; brand mismatch.
- Flutter splash: rendered and passed visual check.
- Login: rendered and passed visual check.
- iOS home-screen label: `Master key academy` is present but truncated as `Masterkeyacad…`.
- `/tmp/mka_home.png`, `/tmp/mka_s1.png`, `/tmp/mka_after.png`; `/tmp/route_signup2.png` was blank and is not evidence.
- Simulator UI automation was unavailable, and the `--route /signup` launch attempt did not produce a usable screen capture.

No claim is made that signup, onboarding, candidate screens, dental learning, quiz, notifications, account, support, or legacy screens are currently visually accepted.

### 5.4 Automated evidence and limitations

- `flutter analyze`: clean on the current application.
- `flutter test`: 66 tests passed across 22 test files.
- Test logs include non-fatal missing-localization warnings in isolated auth harnesses; those tests still pass.
- There is no Android emulator connected. Android is build/manifest-verified only.
- There is no authoritative backend contract, admin project, video infrastructure, legal text, proposal, or Figma update in the workspace.
- Existing docs’ route/test counts are stale and should not be reused as current truth.

### 5.5 Architectural observations relevant to the roadmap

- `appRouter` has no `errorBuilder` and contains no global redirect for account-blocked, expired-session, maintenance, or update-required states.
- `RouteAccess` protects only `/profile`, `/my-learning`, `/certificates`, `/certificate`. Candidate demo routes stay public by design; this must not be mistaken for server authorization.
- `AuthGate` handles authenticated, checking, unverified, and unauthenticated states only.
- `DentalAccessGate` and `CandidateCubit` correctly distinguish level from course entitlement, but both are local.
- Native and Flutter branding are inconsistent: the display name and wordmark are updated, but the native splash still shows `DF`.
- `ReminderPreferencesScreen` is a single local switch and is being used as a stand-in for notification settings.
- `CandidateCodeScreen` is a local verification-code preview and overlaps the real email-verification route.
- `DentalDashboardScreen` duplicates the Home dashboard tab; `AccountSettingsScreen` and `DentalProfileTab` duplicate links.
- Debug-only screens are guarded by `kDebugMode` at route registration, but the legacy marketplace routes themselves are production registrations.
- `VersionUpdateService` and `InternetConnectionService` exist; neither provides an app-level blocking/status UI.

## 6. Screen verdict

**Inventory verdict:** the app contains **94 existing screen surfaces** (91 customer-facing, 3 debug-only), with a coherent local candidate demo and a large amount of secondary template UI. It is **not screen-complete for production**: only 2 surfaces meet the `COMPLETE` bar, 45 existing surfaces need completion/fixes, 44 production legacy surfaces require a keep/migrate/remove decision, 6 standalone customer-facing screens are missing, and only 3 surfaces have current visual evidence.

The correct next step is the eight-batch implementation roadmap in `SCREEN_IMPLEMENTATION_ROADMAP.md`, starting with authentication/onboarding and the backend-backed session foundation. No production screen should be labeled complete until real data or an explicit demo boundary is verified.
