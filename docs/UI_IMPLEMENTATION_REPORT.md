# Master key academy mobile Light Mode implementation report

Updated 2026-10-26. Source visual reference: [Free E-Learning App (Community)](https://www.figma.com/design/L7u5uWwxWb5ACvsn3QVdqo/Free-E-Learning-App--Community-?node-id=0-1). The generic template supplies visual language, not product rules. The app now has **83 production GoRouter destinations** and **three debug destinations**, with five views within Home. The additional Master key academy requirements in the latest client prompt are authoritative; the named `Dental_Fellowship_Platform_Proposal_v2(1).pdf` was not present in the project. This remains a locally interactive **demo MVP**, not a production learning, identity, video or commerce platform.

## Implemented screens and interactions

| Area | Screen destinations and states | Status |
|---|---|---|
| Entry and auth | Three onboarding slides; sign in; sign up; password reset; auth-required prompt | Existing auth forms and provider retained. Guest browsing works. Auth calls depend on the configured custom backend. OTP is not implemented because no verification contract exists. Google sign-in displays an unavailable message. |
| Discovery | Home, course catalog/categories, search, advanced specialty/price/rating filters, saved empty/list, course overview | Three realistic medical mock courses. Search, filters, cards, save/unsave and navigation work locally. Overview includes objectives, instructor, syllabus, demo reviews and price. |
| Enrollment and payment | Checkout, demo method/outcome selection, processing, success/failure/cancellation, already-access state, purchase history | Free enrollment and deterministic mock payments work. Failed/cancelled payments do not grant access. Successful demo payments grant in-memory access once; duplicate attempts are detected. No card data or gateway is used. |
| My Learning | My Learning all/in-progress/completed, curriculum, locked/unlocked lessons, progress and resume | Sequential lesson unlocking and completion work in memory. Home's My Courses section reflects mock enrollment. |
| Lessons | Video, document and case-study lesson presentations, resource row, previous/next, completion | UI and navigation work. Video playback and PDF/resource download are explicit placeholders. |
| Assessments | Quiz instructions, timed multiple-choice questions, question navigation, submit confirmation, results pass/fail, answer review, retry | Three deterministic specialty-specific questions per course; pass mark 2/3. Answers and score are in memory. |
| Certificates | My Certificates, locked/eligible certificate, preview, save demo text copy, copy share text | Requires every lesson complete and a passing quiz. Every certificate states **DEMO** and is not accredited. Saved file is text in app documents, not a PDF credential. |
| Profile and support | Guest profile, edit display name, settings, notification list/detail, statistics, purchase history, FAQ, contact support, logout confirmation | Profile changes, reminder toggle and support confirmation are local only. Notification content is static demo data. |

## Completed local journeys

1. Free: Home/Catalog → Course details → Free checkout → My Learning/Curriculum → Lesson → Progress.
2. Paid: Course details → Checkout → Demo payment selection → Processing → Success → Curriculum/Lesson.
3. Failure: Demo failure → Retry → Checkout; cancellation returns without enrollment; duplicate purchase shows existing access.
4. Learning: Curriculum → complete lesson → next unlocked lesson → updated progress.
5. Exam: Course/Curriculum → instructions → timed questions → confirmation → results → review or retry.
6. Certificate: Complete all four mock lessons and pass the mock quiz → eligible demo certificate → preview/save/copy.
7. Profile: Account → settings, statistics, purchase history, certificates, notifications and support.

## Architecture and data

- Existing `go_router`, `CourseBloc`, `AuthBloc`, `SessionBloc`, DI wrapper, App widget kit, theme tokens and English/Arabic localization were reused. `LearningBloc` holds mock enrollment, payment outcomes, lesson progress, quiz answers/results and purchase history. `ProfileCubit` holds the local display name.
- `MockCourseRepository` provides Anatomy, Cardiology and Pharmacology courses with prices, objectives and four sample lessons each. `MockLearningRepository` provides specialty-specific questions. State is **in memory** and resets on app restart or confirmed logout; no backend APIs were added. Free enrollment and lesson index bounds are checked against the course repository.
- Simulated payment methods are deliberately labeled by their deterministic outcome. The client-only entitlement is for demo use and must not be treated as a production purchase authorization.

## Verification

- `dart format` completed on changed Dart files; localization keys regenerated.
- `flutter analyze lib/src lib/main.dart test`: **no issues**.
- The original pre-Dental wave had **14 passing tests** for guest entry, auth provider builds, discovery, enrollment, payments, lessons, quizzes, session reset and demo certificate eligibility. The later Dental wave extends this suite; see the addendum below for current results.
- `flutter run -d D591529C-4F91-405C-83B7-038484B5AF4F`: Xcode build and launch succeeded on the booted iPhone 16 Pro. The onboarding screen was captured and visually checked on the simulator. Simulator GUI automation lacked Accessibility permission, so later screens were verified through widget navigation tests rather than simulator screenshots.
- Full-project `flutter analyze` **fails with 222 pre-existing issues** in `lib/dataconnect_generated/` and `lib/firebase_options.dart`, whose Firebase/Data Connect packages are absent. These unrelated generated files were not changed.

## Visual differences and remaining nonfunctional integrations

- Verified Figma Light Mode tokens and patterns guide the UI: pale blue background, blue primary, orange accent, rounded cards/actions, course cards, chips, and bottom navigation. New medical checkout, learning, quiz, certificate and support screens are adaptations, **not exact matches to Figma frames**. The original file is a generic course template.
- The repository has no licensed DM Sans/Plus Jakarta font files; the app uses the platform font. Existing general-learning thumbnail art remains and does not depict medical subjects. Fine spacing and typography are approximate. The official Figma MCP hit the Starter-plan tool-call limit during the original inspection, so inaccessible frames are not claimed as implemented.
- Real authentication, account sync, durable progress, course/media APIs, streaming, PDF delivery, push notifications, support delivery, real payment and server-confirmed entitlements are not implemented. Course/quiz mock content is English while new UI labels are localized in English and Arabic. OTP remains dependent on a confirmed backend verification flow.

## Backend integration next steps

Confirm API contracts and access policy; replace the in-memory repositories behind the existing domain contracts; enforce enrollment and paid entitlements on the server; add media delivery, progress sync, exam attempt policy and certificate issuance/verification; then integrate a payment provider only after product and security review. The demo payment UI must never be used as proof of a real purchase.

## Master key academy implementation addendum

The five primary Home tabs now follow the Master key academy information architecture: candidate dashboard, assigned level, Dental learning, lecture/course discussions and candidate profile. Verification, document, device, announcements and notifications are linked from these tabs. The older medical marketplace remains only at the debug route `/debug/legacy-catalog` for regression QA; its checkout is not a Dental access step. The signup form now requires acknowledgment of the one-device policy. The candidate welcome screen links to signup/signin and an explicitly labeled local demo. No successful server registration or verification is fabricated.

### New Dental destinations (24 production + one debug)

| Route name | Path | Candidate-facing purpose |
|---|---|---|
| `candidateWelcome` | `/dental/welcome` | Fellowship introduction and one-device acknowledgment |
| `candidateCode` | `/dental/code-demo` | Email OTP interface preview; code is local only |
| `candidateProfile` | `/dental/profile` | Validated name/email; optional phone/education |
| `candidateProfileReview` | `/dental/profile/review` | Review and edit before verification |
| `documentVerification` | `/dental/document` | PDF/image selection, filename preview/replacement, simulated upload progress, debug failure and retry |
| `verificationStatus` | `/dental/verification` | Not submitted, uploading, pending, approved, rejected and blocked |
| `dentalDashboard` | `/dental/dashboard` | Candidate approval, level and continue-learning summary |
| `dentalLearningHistory` | `/dental/learning-history` | Recently viewed and completed lectures, resume positions |
| `myLevel` | `/dental/my-level` | Assigned Level 1 or Level 2; unassigned state |
| `levelLibrary` | `/dental/level/:level` | Level-specific course collection |
| `dentalModule` | `/dental/module/:id` | Course overview and lectures |
| `dentalLecture` | `/dental/module/:module/lecture/:lecture` | Lecture overview, player, quiz and Ask entry |
| `dentalPlayer` | `/dental/module/:module/lecture/:lecture/player` | Simulated controls, seek, localized quality UI, resume, completion and loading/error/unavailable states |
| `dentalPlayerFullscreen` | `/dental/module/:module/lecture/:lecture/fullscreen` | Fullscreen player interface state |
| `dentalQuiz` | `/dental/module/:module/lecture/:lecture/quiz` | Lecture MCQ, confirmation and attempt history |
| `dentalQuizResult` | `/dental/module/:module/lecture/:lecture/quiz/result` | Demo score, answer review and retry |
| `dentalAsk` | `/dental/module/:module/lecture/:lecture/ask` | Lecture questions and sample dental thread |
| `dentalAskCompose` | `/dental/module/:module/lecture/:lecture/ask/compose` | Local question/reply draft |
| `dentalAskDetail` | `/dental/module/:module/lecture/:lecture/ask/:post` | Thread and replies |
| `dentalConversation` | `/dental/module/:id/conversation` | Separate course-wide discussion and replies |
| `deviceInfo` | `/dental/device` | Current/mismatch/reset/restored device states and support |
| `contentProtection` | `/dental/content-protection` | Clear production policy and demo limitations |
| `dentalAnnouncements` | `/dental/announcements` | Sample announcement list |
| `dentalAnnouncementDetail` | `/dental/announcements/:id` | Sample announcement detail |
| `dentalScenarios` | `/debug/dental-scenarios` | Debug-build-only approval, level, blocked and device scenarios |

`CandidateCubit` is the single in-memory candidate demo state: profile, document status, assigned level, individual course entitlements, device state, lecture position/completion/recent history, quiz attempts/answers, lecture Ask, course conversations and notification read state. `DentalCatalog` contains two levels, two courses per level and two lectures per course. Protected destinations use `DentalAccessGate`; the Cubit also rejects progress, quiz and discussion mutations for candidates without an active entitlement to the specific course, including unapproved, wrong-level, expired, revoked, suspended and device-restricted candidates. The local developer scenario picker, legacy catalog route and simulated upload-failure control are omitted from release builds. All state resets on confirmed logout and app restart.

### Additional study wave created before the Dental specification arrived

Twenty-nine optional production destinations were added: specialty explore/overview, instructor profile, detailed syllabus, resources, notes, bookmarked lessons, study tools, question bank, practice/results, saved and wrong questions, flashcard decks/study/results, student dashboard, goals, schedule, recent courses, exam center/performance, achievements, course announcements/discussion/Ask, reminder preferences and feedback. They share `StudyCubit` local state and remain secondary to the Dental candidate journey. These are Figma-inspired adaptations, not verified frame copies or confirmed first-release requirements.

Account settings now prioritize candidate profile, device information, notification preferences and password help. The primary FAQ covers approval, documents, device reset and demo video. Arabic labels were completed for the existing auth fields used by this flow.

### Completed local Dental journeys

1. Guest → one-device explanation → acknowledged demo → validated profile → review → select a real local PDF/image filename or sample → simulated upload → pending review. Rejected/approved Level 1/Level 2 states are available through debug controls only.
2. Approved Level 1 or 2 → level course catalog → administrator-activated individual course → lecture. Other courses in the same level remain locked. Pending, blocked, device-mismatch, expired, revoked and suspended access is refused by both the gate and candidate state logic.
3. Lecture → simulated player timeline → save resume position → mark complete → next lecture; recent/completed lecture history updates locally. There is no real media stream.
4. Lecture → two deterministic mock dental MCQs → submit confirmation → score, answer review, attempt history and retry. The 2/2 pass threshold is **demo configuration only**.
5. Lecture → Ask thread → local question/reply draft; course → separate general conversation. Sample dental discussions are labeled. No message or report reaches a server.
6. Candidate dashboard → notification center → verification/lecture notification detail; read status updates in memory. Announcements and device-policy/support states are reachable.

### Current verification and remaining requirements

- `dart format` completed. `flutter analyze lib/src lib/main.dart test` reports **no issues**. `flutter test` reports **27 tests passed** after the Dental additions, including candidate profile/document transitions, level and device restrictions, protected lecture navigation, player, mock quiz scoring, Ask/course conversation state and notification navigation. The isolated legacy auth provider test still logs missing localization warnings because its minimal test harness does not load translation assets; the tests pass.
- `flutter run -d D591529C-4F91-405C-83B7-038484B5AF4F --no-resident` completed the iPhone 16 Pro Xcode build and launch after the five-tab Dental update. The onboarding screen was previously captured; native GUI automation lacks Accessibility permission, so inner Dental screens were checked by widget tests rather than simulator captures.
- `flutter build apk --debug` completed successfully after the five-tab update. Gradle emitted a future Kotlin plugin compatibility warning for existing plugins; it did not fail this build.
- The full-project analyzer still includes the previously observed unrelated Firebase/Data Connect generated-file errors; these files were not touched. The targeted application analysis above is clean. No additional Figma access was attempted; inaccessible frames remain unverified.
- Real registration, email/phone verification, password reset confirmation, identity/document upload and administrator approval require Laravel APIs and product contracts. The OTP screen is a **preview**, not identity proof. The document picker selects a filename locally; its upload and review are simulated. Approval and level assignment are debug scenarios, not candidate self-service.
- Video controls, quality and fullscreen are UI simulations. There is no video streaming, HLS, DRM, signed URL, screenshot/recording blocking, moving watermark or real device binding. These must be delivered and verified through backend, AWS and native platform work. The app does not claim content protection is operational.
- Lecture progress, quiz attempts, discussions, notifications and announcements are in memory. Push delivery, moderation, support/report delivery, durable sync, official quiz policy and per-lecture resources await backend contracts. The existing generic mock checkout remains secondary and is not a Dental access requirement. Existing general-learning thumbnail art and platform font remain visible; fine visual matching to inaccessible Figma frames cannot be claimed.

Next implementation should define the Laravel candidate/approval/level and document contracts first, then enforce authorization and single-device binding on the server, integrate protected video delivery, and connect quiz/Ask/conversation/notification persistence. The production mobile app also needs native recording-policy implementation and device QA on Android and iOS.
