# Master Key Academy: Project Status & Handoff Report

| | |
|---|---|
| **Document owner** | Flutter team |
| **Audience** | Backend (Laravel) team, Frontend team, Project management |
| **App package** | `com.example.cources` — Flutter 3.5+, Dart 3, `flutter_bloc`, `go_router`, Dio |
| **API base URL** | `https://clinic.rcvryclub.tech/api` (`.env` → `API_BASE_URL`) |
| **Report date** | 2026-11-16 |
| **Build health** | `flutter analyze` → **0 issues** · `flutter test` → **327 / 327 passed** |

> **How to read this document.** Section 2 is the contract between the two teams.
> Section 3 is the Backend team's to-do list. Section 4 is the Frontend team's
> to-do list. Section 5 contains rules that are **not negotiable** without a
> written change to this document — several of them exist because breaking them
> silently corrupts a candidate's record.

---

## 1. Executive Summary

The mobile client's **data layer is complete and tested**. Every endpoint the
app will ever call is defined in exactly one place (`ApiContract`), every
response is strictly validated, and every error is mapped to a typed failure by
a single authority (`ApiErrorMapper`). Authentication, the level lifecycle, and
the attempt-scoped assessment flow are implemented end to end against the agreed
contract.

Three things are true at the same time, and the project's current risk comes
from the gap between them:

1. **The client is ahead of the server.** The app is wired for the full
   contract; most of it is not yet served. The app fails closed where the
   backend is missing — it never substitutes demo content in a release build.
2. **The UI is ahead of its own navigation.** The new level flow (level details,
   idempotent start, server-owned completion) is built, routed and tested, but
   the main home tabs still point at an older, parallel surface. The new flow is
   effectively unreachable from the app's primary navigation. This is the
   single largest frontend gap and is described in §4.1.
3. **Two internal documents disagree about what is live.** See §3.1. This must
   be resolved before any release planning.

Two blockers sit entirely outside application code and will stop a device build
regardless of how much is implemented: the **TLS certificate** does not cover
the API hostname, and `/v1/me` returns **403 until the initial password is
replaced**. Both are described in §3.2.

### Status at a glance

| Area | State |
|---|---|
| API contract definition (78 path constants) | ✅ Complete, single source of truth |
| Response validation (DTO layer) | ✅ Complete, strict |
| Error code → typed failure mapping | ✅ Complete, 29 tests |
| Error → UI destination routing | ✅ Complete, 9 tests |
| Auth flow (login → pending → active) | ✅ Complete, 6 widget tests |
| Level lifecycle (start / progress / completion) | ✅ Complete, 26 tests |
| Assessment attempt lifecycle | ✅ Complete |
| Home tab → new level flow navigation | ❌ **Not wired** |
| Auxiliary account features (password reset, profile edit, email) | ❌ No backend endpoints |

---

## 2. Feature Integration Matrix

Legend — **Frontend:** ✅ Done · 🟡 Partial · ❌ Missing. **Backend:**
✅ Live · ❌ Not implemented (404) · ⚠️ Disputed (see §3.1) · ➖ Out of scope.

### 2.1 Authentication & Account

| Feature | API Endpoint | Frontend | Backend | Notes |
|---|---|---|---|---|
| Sign in | `POST /v1/auth/login` | ✅ | ✅ | Sends `X-Installation-Secret`, `X-Device-Id`, `X-Device-Platform` on every call. Reads `status` and `password_change_required` from the response to decide the next screen. |
| Replace initial password | `POST /v1/auth/initial-password` | ✅ | ✅ | Screen S009. Back navigation is blocked. Adopts a rotated token if one is returned; otherwise keeps the existing token. |
| Session restore | `GET /v1/me` | ✅ | ✅ | `password_changed_at == null` routes to S009. A 401/403 clears the stored token. |
| Sign out | `POST /v1/auth/logout` | ✅ | ✅ | The local token is always cleared, even if the server rejects the call. |
| Account flags | `GET /v1/candidate/account-flags` | ✅ | ❌ | Drives the first-login gate (`AuthGate`). Falls back to the `/v1/me` signal today. |
| Forgot password | — | ❌ | ➖ | No endpoint exists. The client returns an explicit "not available on this backend" failure rather than calling a 404. See §3.3. |
| Reset password | — | ❌ | ➖ | Same as above. |
| Sign up | — | ❌ | ➖ | Intentional — accounts are created by an administrator. |
| Email verification / resend | — | ❌ | ➖ | Same as above. `/v1/me` exposes no verification flag by agreement. |
| Update profile | `PATCH /v1/candidate/profile` | 🟡 | ❌ | Screen exists; the endpoint is not served. Profile completion is therefore **non-blocking** in real mode (`DeliveredFeatures.profileCompletionBlocks`). |
| Candidate profile (read) | `GET /v1/candidate/profile` | ✅ | ❌ | |

### 2.2 Level Lifecycle — *the subject of the Level Completion handoff*

| Feature | API Endpoint | Frontend | Backend | Notes |
|---|---|---|---|---|
| My levels | `GET /v1/my-levels` | ✅ | ⚠️ | Authoritative list. Powers `/learning`. |
| Level details | `GET /v1/levels/{level}` | ✅ | ⚠️ | New `LevelDetailsScreen`. Previously defined but unused; now has a real screen. |
| **Start level** | `POST /v1/levels/{level}/start` | ✅ | ❌ | **200 OK, never 201.** Strictly idempotent. Called on every level open. |
| **Level progress** | `GET /v1/levels/{level}/progress` | ✅ | ❌ | **`data: null` means "not started"** and is handled as a valid answer, not an error. |
| Completion celebration | *(derived from progress)* | ✅ | ➖ | Shown only when the server reports `status: "completed"`. Displays `completed_at` and nothing else. |
| Modules | `GET /v1/modules/{id}` | ✅ | ⚠️ | |
| Lectures | `GET /v1/lectures/{id}` | ✅ | ⚠️ | |
| Lecture resources | `GET /v1/resources/{id}/download` | ✅ | ⚠️ | |

### 2.3 Assessments (attempt-scoped contract)

| Feature | API Endpoint | Frontend | Backend | Notes |
|---|---|---|---|---|
| Load assessment | `GET /v1/assessments/{assessment}` | ✅ | ❌ | **Must return `level_id`** — see §3.4. |
| Start or resume attempt | `POST /v1/assessments/{assessment}/attempts` | ✅ | ❌ | Idempotent. Pins the release server-side. |
| Reload attempt | `GET /v1/attempts/{attempt}` | ✅ | ❌ | |
| Save one answer | `PUT /v1/attempts/{attempt}/answers/{question}` | ✅ | ❌ | Client enforces **exactly one** integer in `selected_option_ids` before sending. |
| Submit | `POST /v1/attempts/{attempt}/submit` | ✅ | ❌ | Idempotent; a retry after a timeout is safe. |
| Result | `GET /v1/attempts/{attempt}/result` | ✅ | ❌ | `is_passed: true` triggers the mandatory level-progress re-check. |
| Answer review | `GET /v1/attempts/{attempt}/review` | ✅ | ❌ | Opens only when policy and server allow. `409 REVIEW_NOT_AVAILABLE` is handled. |
| Legacy scoped quiz/exam | `/v1/{scope}/{id}/assessment` | 🟡 | ➖ | **Debug builds only.** Superseded by the attempt-scoped contract above; retained as a compatibility path. |

### 2.4 Content, Playback & Progress

| Feature | API Endpoint | Frontend | Backend | Notes |
|---|---|---|---|---|
| My courses | `GET /v1/candidate/courses` | ✅ | ❌ | Powers the current home tabs. |
| Course details | `GET /v1/courses/{id}` | ✅ | ❌ | |
| Course progress | `GET /v1/courses/{id}/progress` | ✅ | ❌ | Server-reported lecture counts. **Not** a level-completion signal. |
| Playback authorization | `POST .../playback-authorizations` | ✅ | ❌ | YouTube and protected-HLS sources supported. `410` / `PLAYBACK_AUTHORIZATION_EXPIRED` re-requests. |
| Lecture progress | `PUT .../lectures/{id}/progress` | ✅ | ❌ | Coalesced, serialized, and retried from an encrypted account-scoped outbox. Completion is a *request*, never a local decision. |
| Lecture attachments (PDF) | `GET .../attachments`, `.../view-url` | ✅ | ❌ | Short-lived signed URLs only. |
| Entitlements | `GET /v1/candidate/entitlements` | ✅ | ❌ | |

### 2.5 Social, Notifications & Device

| Feature | API Endpoint | Frontend | Backend | Notes |
|---|---|---|---|---|
| Comments (lecture / module / course) | `/v1/{scope}/{id}/comments` | ✅ | ❌ | Hidden in release until delivered. |
| Module discussions | `/v1/modules/{id}/discussions` | ✅ | ❌ | Hidden in release until delivered. |
| Notification inbox | `/v1/candidate/notifications` | ✅ | ❌ | Hidden in release until delivered. |
| Notification preferences | `/v1/candidate/notification-preferences` | ✅ | ❌ | |
| Device session | `GET /v1/candidate/device` | ✅ | ❌ | |
| Device change request | `POST /v1/candidate/device-change-requests` | ✅ | ❌ | Hidden in release until delivered. |
| Certificates | `/v1/candidate/certificates` | 🟡 | ❌ | Pre-existing feature, hidden in release. **Explicitly excluded from the level-completion flow** — see §5.1. |
| Support requests | `POST /v1/candidate/support-requests` | ✅ | ❌ | |
| App version check | `GET /v1/app/version` | ✅ | ❌ | |

---

## 3. Backend Gaps & Required Actions

### 3.1 ⚠️ BLOCKING AMBIGUITY — two internal documents disagree

Both of the following were committed in the **same commit** (`0ab7e88`) and
contradict each other:

| Source | Claim |
|---|---|
| `backend/API_CONTRACT.md` | "Auth — 4 endpoints — Implemented and verified live on **2026-11-04**. Everything else — 45 — Not implemented, currently 404." |
| `lib/src/config/delivered_features.dart` | "Delivered: auth (login / logout / initial-password / me), **the learning tree** (`/v1/my-levels`, `/v1/levels/{id}`, `/v1/modules/{id}`, `/v1/lectures/{id}`) **and lecture resources** (`/v1/resources/{id}/download`)." |

**Action required (Backend team, highest priority):** confirm in writing which
of the two is accurate. Everything marked ⚠️ in §2.2 depends on the answer, and
release planning cannot proceed without it. The Frontend team will then correct
whichever document is wrong.

### 3.2 Blockers outside the API code

These will stop a real device build regardless of endpoint coverage.

| # | Blocker | Detail | Owner |
|---|---|---|---|
| **B1** | **TLS certificate does not cover the API hostname** | The presented certificate's SAN lists only `rcvryclub.tech` and `www.rcvryclub.tech`. `clinic.rcvryclub.tech` is **not** covered, so Dio/Android/iOS reject the connection with `CERTIFICATE_VERIFY_FAILED`. Only `curl -k` gets through. **Fix:** reissue the certificate including `clinic.rcvryclub.tech`, or move the API to a covered hostname. **A certificate-bypass callback will not be added to the app** — it would disable TLS verification for every user. | Infrastructure |
| **B2** | **`/v1/me` and `/v1/auth/logout` return 403 until the initial password is replaced** | The app handles this correctly (it routes to S009), but it means **session restore is unavailable before the first password change**. Please confirm this is intended rather than a side effect. | Backend |

### 3.3 Endpoints the Frontend needs that do not exist

The app currently returns an explicit *"this feature is not available on the
connected backend yet"* failure for each of these instead of calling a route
that would 404.

| Feature | Expected endpoint | Decision needed |
|---|---|---|
| Forgot password | `POST /v1/auth/forgot-password` | Build it, or confirm permanently out of scope (admins reset passwords manually). |
| Reset password | `POST /v1/auth/reset-password` | Same. |
| Profile update | `PATCH /v1/candidate/profile` | **Needed.** The edit screen exists but cannot save. Until it ships, profile completion must remain non-blocking. |
| Email resend / verification | — | Confirm permanently out of scope. `/v1/me` deliberately exposes no `email_verified_at`; **adding that field will make the app start treating `null` as unverified — coordinate before adding it.** |
| Certificate file download | `GET /v1/candidate/certificates/{id}/file-url` | Only relevant to the pre-existing certificates feature. **Not** part of level completion. |

### 3.4 Required field additions

| # | Request | Why it matters |
|---|---|---|
| **F1** | **`GET /v1/assessments/{id}` must return `level_id`** (or `level`) | Without it the app cannot know which level to re-check after a passing attempt, so **the level-completion celebration will never appear**. This is the highest-value single field in the contract. |
| **F2** | `GET/POST /v1/levels/{id}/progress\|start` must always return `started_at` | The client treats a missing `started_at` as a broken contract (`ServerFailure`). The agreed response shape always includes it. |
| **F3** | Confirm the literal values of `status` in the login response | The parser accepts `active`, `pending`, `suspended`, and `other_device` / `device_conflict` / `device_reset_required` / `bound_to_other_device`. Please confirm the canonical strings so the tolerant aliases can be narrowed. |

### 3.5 The ten response mistakes that break the client

Repeated here because the DTO layer validates strictly: a violation produces an
error screen instead of content.

1. `id` returned as a **number** instead of a string → `'id' => (string) $this->id`.
2. `simplePaginate()` / `cursorPaginate()` instead of `paginate()` → `meta.last_page` and `meta.total` are missing, read as `0`, and the page is rejected.
3. An empty collection that omits pagination meta → must still report `current_page: 1, last_page: 1, total: 0`.
4. **`401` where `403` is meant** → the user is signed out mid-session. Use `403` for "authenticated but not entitled".
5. `is_newly_registered` or `profile_complete` missing from the profile payload.
6. `entitlement_status` missing from a course, or `completed` missing from a lecture.
7. `started_at` missing from a level-progress payload (see F2).
8. `201` instead of **`200`** from `POST /v1/levels/{level}/start`.
9. An error `message` longer than 300 characters — it is truncated before display.
10. A machine code placed only in the HTTP status with no `error.code` — the app then falls back to generic status copy, which is exactly the problem this contract was written to fix.

---

## 4. Frontend Gaps & Pending UI Work

### 4.1 🔴 CRITICAL — the new level flow has no entry point

**Finding.** `AcademyLearningScreen` (route `/learning`) is the only screen that
lists levels from `GET /v1/my-levels`, and it is the only path to the new
`LevelDetailsScreen` (`/academy/levels/:level`), the idempotent start call, and
the completion celebration.

It is currently reachable from exactly **two** places:

* the profile-setup screen, once, immediately after setup completes;
* the level-completion screen's own "back to my learning" button.

It is **not reachable from any of the four main home tabs.** A candidate who
signs in normally will never see the new level flow.

**Root cause.** Two parallel learning surfaces exist:

| Surface | Data source | Status |
|---|---|---|
| Home tabs (`DentalHomeTab`, `DentalLearningTab`) | `GET /v1/candidate/courses` via `CandidateApiCubit`, plus a **local `DentalCatalog`** for some panels | Older; still the default landing experience |
| `/learning` → `/academy/levels/:level` | `GET /v1/my-levels` → `GET /v1/levels/{id}` → `POST /start` → `GET /progress` | New; matches the Level Completion handoff |

**Required work:** point the home tabs at the level surface and retire the
parallel path. Until this is done, everything in §2.2 is dead code in practice.

### 4.2 Home tab data binding

| Item | Current state | Work needed |
|---|---|---|
| `DentalHomeTab` | Reads `CandidateCubit` + the local `DentalCatalog`, gated by `localContentEnabled` | Rebind to server data; remove the local catalog dependency |
| `DentalLearningTab` | Real mode uses `_RemoteHomeCourses`; mock mode uses `DentalCatalog` | Repoint to the level surface (§4.1) |
| `DentalDiscussionsTab` | `CandidateApiCubit.myCourses` | Fine; blocked on the backend only |
| `DentalProfileTab` | `CandidateCubit` | Rebind to `GET /v1/candidate/profile` once update lands |

### 4.3 Quiz & assessment UI

| Item | State | Work needed |
|---|---|---|
| Attempt-scoped assessment (`/assessments/:id`) | ✅ Complete — load, start/resume, answer persistence, server deadline countdown, auto-submit, result, review | None. Blocked on the backend only. |
| Legacy scoped quiz (`dentalQuiz`) and exams (`moduleExam`, `levelExam`) | 🟡 Debug builds only, behind `DeliveredFeatures.undeliveredVisible` | **Decide and schedule removal.** Two assessment stacks is a maintenance liability; the legacy one should be deleted once the new one runs against a live server. |
| Entry points into assessments | 🟡 | The level final exam and module exam buttons exist on `LevelDetailsScreen`, but depend on §4.1 being fixed to be reachable. |

### 4.4 Level completion screen

| Item | State |
|---|---|
| Celebration screen, server `completed_at`, animation | ✅ Complete |
| Automatic trigger after a passing attempt | ✅ Complete — but see **F1** in §3.4; without `level_id` it cannot fire |
| Absence of certificate / download / resend / restart | ✅ Enforced by test — a test fails if any of those words appears on the screen |

### 4.5 Error screens

| Screen | State |
|---|---|
| Account suspended (`/account/suspended`) | ✅ Complete, back navigation blocked, shows the server's reason |
| Device limit reached (`/account/device-limit`) | ✅ Complete, support contact action |
| Full-screen failure view (level denied / content unavailable / assessment unavailable) | ✅ Complete, reusable |
| Forced initial password (S009) | ✅ Complete, back navigation blocked |
| Generic application status screens | ✅ Pre-existing |

### 4.6 Known minor items

| # | Item | Impact |
|---|---|---|
| M1 | The completion screen re-reads `GET /progress` once because it owns a separate cubit instance | One redundant GET. Safe (server is authoritative); optimisable by passing the DTO through navigation. |
| M2 | Module-level "X of Y lectures" counters remain | **Intentional.** These are server-reported viewing facts from `GET /v1/courses/{id}/progress`, not level-completion claims. The level-level counter was removed. Flag if you want these gone too. |
| M3 | Pre-existing certificates feature remains behind `DeliveredFeatures` | Untouched by this work. Separate decision. |
| M4 | Dead code: `lib/dataconnect_generated/` (Firebase Data Connect sample for a *movies* app), `functions/`, `medical-functions/`, `hs_err_pid2668.log` (100 KB JVM crash log) | Repository hygiene. Safe to delete. |

---

## 5. Strict Business Rules & Error Handling

### 5.1 Level completion — the Golden Rules

These are enforced in code and protected by tests. **Do not relax any of them
without updating this document first.**

| # | Rule | Rationale | Enforcement |
|---|---|---|---|
| **G1** | **Completion is never computed on the client.** | The API does not return the requirement list, so any local number would be invented. | The level "X of Y modules" counter and its derived progress bar were removed. |
| **G2** | **`POST /start` is called whenever a candidate opens a level.** | It is strictly idempotent; repeating it is free. | Called from `LevelDetailsScreen`; concurrent calls are collapsed. |
| **G3** | **Going straight to an assessment is also valid.** | Starting an attempt pins the release server-side anyway. | No client-side ordering is enforced. |
| **G4** | **After `is_passed: true`, the client MUST call `GET /levels/{level}/progress`.** | Only the server knows whether that attempt completed the level. | Fires once per result; guarded against repeats. |
| **G5** | **The celebration appears only when the server says `status: "completed"`.** | | Verified by widget test. |
| **G6** | **No certificate screen, no download button.** | The app does not own certificates for level completion. | A test fails if "certificate" or "download" appears on the screen. |
| **G7** | **No "resend email" button.** | The server sends the congratulations email; the app has no say in it. | A test fails if "resend" appears on the screen. |
| **G8** | **No restart for a completed level.** | | A test fails if "restart" or "retake" appears. |
| **G9** | **A newer published release never prompts a restart.** | `release_version` is pinned server-side and stays pinned. | The client reads `release_version` but never compares it against anything. |
| **G10** | **`data: null` from `/progress` means "not started", not an error.** | | Parsed by a dedicated nullable path; shows "You have not started this level yet." |
| **G11** | **An unknown `status` value never reads as completed.** | Forward compatibility without false positives. | Degrades to `unknown`; `isCompleted` stays false. |

### 5.2 API error code → UI behaviour

The backend reported that the app was showing generic messages instead of the
specific, actionable ones it returns. That is fixed. **The `error.code` now
takes precedence over the HTTP status** — if a code arrives with an unexpected
status, the app still does the right thing.

**In every row below, the server's own `message` is displayed verbatim.** The
local copy in the last column is a fallback used only when the server sends no
message.

| HTTP | `error.code` | Typed failure | UI behaviour | Side effect |
|---|---|---|---|---|
| 403 | `ACCOUNT_SUSPENDED` | `AccountSuspendedFailure` | Navigate to the **Account Suspended** screen. Back navigation blocked. Actions: contact support, sign in. | **Local token cleared.** |
| 409 | `DEVICE_RESET_REQUIRED` | `DeviceResetRequiredFailure` | Navigate to the **Device Limit Reached** screen with a support contact button. Back navigation blocked. | — |
| 403 | `PASSWORD_CHANGE_REQUIRED` | `PasswordChangeRequiredFailure` | Force-redirect to **S009** (initial password). **No back navigation.** | Short-lived token retained. |
| 409 | `LEVEL_NOT_AVAILABLE` | `LevelNotAvailableFailure` | **Toast/snackbar only.** The candidate stays where they are. Fallback: "This level has no published release." | — |
| 403 | `LEVEL_ACCESS_DENIED` | `LevelAccessDeniedFailure` | **Full-screen** takeover with a support action. Not retryable on the page. | — |
| 404 | `CONTENT_NOT_AVAILABLE` | `ContentNotAvailableFailure` | **Full-screen** takeover. | — |
| 404 | `ASSESSMENT_NOT_AVAILABLE` | `AssessmentNotAvailableFailure` | **Full-screen** takeover. | — |
| 401 | `UNAUTHENTICATED` | `UnauthorizedFailure` | Redirect to **S039** (`/auth-required`) with the return path preserved. | `SessionExpiryService` fires; **token cleared**. |
| 409 | `REVIEW_NOT_AVAILABLE` | *(read via `Failure.code`)* | Inline "review locked" message on the result screen. | — |
| 410 | `PLAYBACK_AUTHORIZATION_EXPIRED` | `AccessExpiredFailure` | Silently re-request a playback authorization. | — |
| 422 | *(validation)* | `ValidationFailure` | **Field-specific errors rendered under each matching text field.** | — |
| *other 4xx/5xx* | *(unknown)* | Status-based failure | Inline error with retry. | — |

**422 field bag.** Laravel's default key is `errors`; this API uses `error`.
**Both spellings are accepted.** A bag containing only `{"code": "..."}` is
correctly treated as a machine code, not a field bag.

### 5.3 Authentication flowchart

```
POST /v1/auth/login
  (headers: X-Installation-Secret, X-Device-Id, X-Device-Platform)
        │
        ├─ status == suspended ───────► token CLEARED ──► Account Suspended screen
        │
        ├─ status == other device ────► token CLEARED ──► Device Limit screen
        │
        ├─ password_change_required ──► short-lived token SAVED
        │      (or password_changed_at == null)
        │                                   │
        │                            S009 — Initial Password
        │                            (no back navigation)
        │                                   │
        │                     POST /v1/auth/initial-password
        │                                   │
        │                      token rotated if returned,
        │                      otherwise existing token kept
        │                                   │
        │                                   ▼
        └─ status == active ──────────► token SAVED ──────► Home
                                                              │
                                             GET /v1/my-levels
                                             GET /v1/levels/{id}
                                             POST /v1/levels/{id}/start   (idempotent)
                                                              │
                                                      Study / Assessments
                                                              │
                                          POST /v1/attempts/{id}/submit
                                                              │
                                                    is_passed == true?
                                                         │        │
                                                        yes       no ──► stay on result
                                                         │
                                       GET /v1/levels/{id}/progress   ◄── MANDATORY
                                                         │
                                               status == "completed"?
                                                    │          │
                                                   yes         no ──► stay on result
                                                    │
                                   Celebration screen (completed_at only —
                                   no certificate, no email, no restart)
```

### 5.4 Non-negotiable client-side invariants

| # | Invariant |
|---|---|
| **I1** | `selected_option_ids` must contain **exactly one** non-negative integer. `[]` and `[1,2]` are rejected locally with a `ValidationFailure` **before** any network call. |
| **I2** | All credentials (`Authorization`, `X-Device-Id`, `X-Installation-Secret`) are attached **only** to the configured HTTPS API origin. Plain HTTP is accepted only for `localhost` in debug builds. |
| **I3** | Mock fixtures are **unreachable in release builds** — enforced twice, by `ApiRuntime` and again by `MockApi`. |
| **I4** | `BackendApiClient` **fails closed**: with no configured API it returns `BackendUnavailableFailure` and never substitutes local content. |
| **I5** | Lecture completion is a *request to the server*, never a local decision. Failed progress writes are retried from an encrypted, account-scoped outbox. |
| **I6** | The client never grades an answer, decides a pass/fail, or discloses a correct answer. The attempt timer is a UX aid; `expires_at` is authoritative **and must also be enforced server-side**. |
| **I7** | No TLS certificate bypass will be added to the app under any circumstances. |

---

## 6. Next Steps (Action Plan)

### Immediate — blocking (this week)

* **[Backend]** Resolve the §3.1 documentation contradiction: state in writing which endpoints are live today.
* **[Infrastructure]** Fix **B1** — reissue the TLS certificate to cover `clinic.rcvryclub.tech`, or move the API to a covered host. *Nothing can be verified on a real device until this is done.*
* **[Backend]** Confirm **B2** — is the 403 on `/v1/me` before the first password change intentional?
* **[Frontend]** Fix **§4.1** — wire the home tabs to `/learning` so the new level flow is reachable. *The entire level feature is unusable until this lands.*

### Short term — unblock the level feature (next sprint)

* **[Backend]** Implement `POST /v1/levels/{level}/start` (**200, idempotent**) and `GET /v1/levels/{level}/progress` (**`data: null` when not started**).
* **[Backend]** Add `level_id` to `GET /v1/assessments/{id}` (**F1**) — without it the completion celebration can never fire.
* **[Backend]** Confirm the canonical `status` strings in the login response (**F3**).
* **[Frontend]** Retire the parallel home-tab learning surface and the local `DentalCatalog` dependency once the above are live.
* **[Both]** Run an end-to-end pass: sign in → pending → S009 → active → level start → assessment → pass → completion.

### Medium term — close the auxiliary gaps

* **[Backend]** Implement the attempt-scoped assessment endpoints (§2.3) and the content endpoints (§2.4).
* **[Backend]** Implement `PATCH /v1/candidate/profile`, then **[Frontend]** re-enable blocking profile completion.
* **[Both]** Decide the permanent scope of forgot/reset password and email verification (§3.3) and record the decision here.
* **[Frontend]** Delete the legacy scoped quiz/exam stack once the attempt-scoped flow is proven live.

### Housekeeping

* **[Frontend]** Remove dead code listed in **M4**.
* **[Frontend]** Update `CLAUDE.md` — it still describes a Firebase backend and a light-only theme; the app is now Laravel-only with a `ThemeCubit` and a dark theme.
* **[Both]** Treat this document as the single source of truth; amend it rather than letting side documents drift again (§3.1 is what happens otherwise).

---

## Appendix A — Test Coverage of This Contract

| Test file | Tests | Covers |
|---|---|---|
| `test/api_error_mapper_test.dart` | 29 | Every code in §5.2; code-beats-status precedence; 422 field bag (both spellings); transport errors; request-id handling; message truncation |
| `test/level_progress_test.dart` | 21 | Paths and verbs; 200-not-201; **idempotency**; pin stability across releases; `data: null` vs completed; unknown status; `LevelProgressCubit` |
| `test/api_failure_handler_test.dart` | 9 | Each error row reaching its required destination; token clearing; session expiry |
| `test/save_attempt_answer_request_test.dart` | 8 | **I1** — `[]`, `[1,2]` and negatives rejected before the network |
| `test/level_completion_flow_test.dart` | 5 | One re-check on pass, none on fail; celebration on `completed`; **G6–G8** absence assertions |
| `test/auth_ui_test.dart` | 6 (new) | §5.3 — pending → S009 with no back; active → home; suspended; device conflict; forced password change |
| `test/route_access_test.dart` | 4 (new) | Terminal destinations protected from the session listener |
| *Full suite* | **327** | All passing |

## Appendix B — Where Things Live

| Concern | File |
|---|---|
| Endpoint paths (single source of truth) | `lib/src/services/api/api_contract.dart` |
| Error code constants & mapping authority | `lib/src/utils/api_error_mapper.dart` |
| Typed failure hierarchy | `lib/src/utils/failure.dart` |
| Failure → UI destination routing | `lib/src/shared/helpers/api_failure_handler.dart` |
| Level lifecycle service | `lib/src/services/api/learning_api_service.dart` |
| Level progress state | `lib/src/features/dental/presentation/bloc/level_progress_cubit.dart` |
| Level details / completion screens | `lib/src/features/dental/presentation/screens/level_*.dart` |
| Auth service & session shape | `lib/src/services/api/auth_api_service.dart`, `auth_dto.dart` |
| Assessment lifecycle | `lib/src/features/assessments/` |
| Delivered-feature flags | `lib/src/config/delivered_features.dart` |
| Real-vs-mock wiring (DI root) | `lib/src/shared/wrappers/state_wrapper.dart` |
| Machine-readable API spec | `backend/openapi.yaml`, `backend/API_CONTRACT.md` |
