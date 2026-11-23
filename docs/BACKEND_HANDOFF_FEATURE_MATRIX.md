# Master Key Academy — Backend Handoff & Feature Matrix Report

| | |
|---|---|
| **Audience** | Backend (Laravel) team |
| **Prepared by** | Flutter team — code audit of `lib/` + live probe of the production API |
| **Report date** | 2026-11-22 |
| **App** | `cources` (`com.example.cources`) · Flutter 3.44.6 / Dart 3.12.2 · `flutter_bloc`, `go_router`, Dio |
| **API base URL** | `https://clinic.rcvryclub.tech/api` (`.env` → `API_BASE_URL`, `API_MODE=real`) |
| **Build health** | `flutter analyze` → **0 issues** · `flutter test` → **352 / 352 passed** |
| **Audit method** | Every row below was read out of the source **and** confirmed against the live server |

> **How endpoint status was determined (no guessing).** Each path was called on the
> live API with `Accept: application/json` and no token. Laravel answers:
> **`401`** = route exists, needs auth · **`405`** = route exists, different HTTP verb ·
> **`404`** = **route does not exist**. Raw results are in [Appendix A](#appendix-a--raw-live-probe-results).

---

## ملخص تنفيذي (بالعربي)

تطبيق الفلاتر **خلص وجاهز للإنتاج** على كل الـ endpoints اللي الباك إند سلّمها.
الـ **18 endpoint** المسلّمة (تسجيل الدخول، تغيير الباسورد الأولي، `/v1/me`، شجرة
التعلّم بالكامل levels/modules/lectures، تحميل الملفات، ودورة الامتحانات كاملة
من أول البدء لحد المراجعة) كلها **موصّلة ومتأكد منها بالتجربة على السيرفر الفعلي**،
وعليها 352 تست كلهم ناجحين و `flutter analyze` بصفر مشاكل.

**خبر حلو:** مشكلة شهادة الـ TLS **اتحلّت**. الشهادة الجديدة (من Let's Encrypt،
صادرة 4 نوفمبر 2026 وسارية لحد 2 فبراير 2027) بتغطّي `clinic.rcvryclub.tech`،
والاتصال بقى بيوصل من غير `curl -k`. الكلام القديم في `backend/README.md`
و `docs/PROJECT_STATUS_AND_HANDOFF.md` عن الشهادة **بقى قديم ولاغي**.

**اللي لسه حابس الإطلاق:**

1. **🔴 الفيديو مش بيشتغل خالص.** شاشة المشغّل (YouTube + HLS، استكمال من آخر
   مكان، منع تصوير الشاشة، fullscreen) متبنية ومتوصّلة بالكامل — بس الـ endpoint
   `POST /v1/courses/{course}/lectures/{lecture}/playback-authorizations` بيرجع
   **404**. التطبيق بياخد مصدر الفيديو من هنا **وبس** — مفيش أي مصدر تاني.
   ده أهم بند في التقرير كله: من غيره مفيش محاضرة واحدة تتفرّج.
2. **🔴 تعديل البروفايل** (`PATCH /v1/candidate/profile`) بيرجع 404.
3. **🔴 أكواد الأخطاء** (`error.code`) السيرفر مش بيبعتها خالص — حاليًا بيرجع
   `"error": null`. التطبيق محتاجها لتوجيه شاشات الحظر/الجهاز/تغيير الباسورد.
4. **🟡 شاشات شغّالة بترجع 404 للمستخدم دلوقتي:** الإشعارات، معلومات الجهاز،
   أسئلة المحاضرة (Q&A)، مرفقات المحاضرة.
5. **🟡 ملاحظة صغيرة:** أي request من غير هيدر `Accept: application/json`
   بيرجع **500** بدل 401. التطبيق بيبعت الهيدر دايمًا، فمش مشكلة عليه — بس
   يستحسن يتظبط.

تفاصيل كل بند، بالمسار والـ verb وشكل الـ response المطلوب، في الجداول تحت.

---

## 1. Executive Summary

The Flutter client is **complete, analyzed clean, and fully tested** against everything
the backend currently serves. All **18 delivered endpoints** — authentication
(`login`, `logout`, `initial-password`, `me`), the entire learning tree
(`my-levels`, `levels/{id}`, idempotent `levels/{id}/start`, `levels/{id}/progress`,
`modules/{id}`, `lectures/{id}`), resource downloads (`resources/{id}/download`),
and the full assessment attempt lifecycle (`assessments/{id}`,
`assessments/{id}/attempts`, and the five `attempts/{id}` calls) — are wired,
strictly validated, error-mapped, and covered by **352 passing tests** with
**0 analyzer issues**.

**The TLS blocker is resolved.** A Let's Encrypt certificate issued
2026-11-04 (valid to 2027-02-02) with SAN `DNS:clinic.rcvryclub.tech` is now
being served, and plain `curl` (no `-k`) completes the handshake. Earlier
statements in `backend/README.md` and `docs/PROJECT_STATUS_AND_HANDOFF.md` that
the certificate does not cover the API hostname are **obsolete** — this report
supersedes them. Those same documents also still say "4 endpoints working / 45
return 404"; that is also obsolete: **18 are live.**

What remains is a clean, well-bounded list of missing endpoints:

- **The single hard launch blocker is video playback.** The player screen is
  built end to end (YouTube IFrame + protected HLS, resume position, expiry
  re-authorization, screen-capture blocking, fullscreen, lecture-to-lecture
  navigation), but
  `POST /v1/courses/{course}/lectures/{lecture}/playback-authorizations`
  returns **404**. That endpoint is the app's **only** source of a video
  source — the delivered `GET /v1/lectures/{id}` carries `has_video` but no
  video id or URL. **Until it ships, zero lectures can be watched.**
- **Profile update** (`PATCH /v1/candidate/profile`) returns 404, so the
  candidate cannot change their own details.
- **No machine error codes are being sent.** The live error envelope is
  `{"message": "...", "error": null}`. The client routes suspension, device
  binding and the initial-password gate off `error.code`; without those codes
  those states degrade to a generic "Forbidden" message.
- **Four screens are reachable in a release build today and will show an error
  or empty state** because their endpoints 404: notification inbox, device
  info, lecture Q&A, lecture attachments.

The client **fails closed** everywhere: it never substitutes demo content in a
release build. Mock-backed screens are compiled out of release via
`DeliveredFeatures.undeliveredVisible`, and features whose endpoints are
missing either render their real empty state or fail loudly — a candidate is
never shown content no administrator wrote.

### Status at a glance

| Area | State |
|---|---|
| TLS certificate covering `clinic.rcvryclub.tech` | ✅ **Resolved** (verified live) |
| Auth: login → initial password → session restore | ✅ Live & wired |
| Learning tree: levels → modules → lectures | ✅ Live & wired |
| Level lifecycle: idempotent start, server-owned completion | ✅ Live & wired |
| Assessment attempt lifecycle (6 endpoints) | ✅ Live & wired |
| Lecture resource downloads (signed URL) | ✅ Live & wired |
| Home/learning tabs → new level flow navigation | ✅ **Fixed** (was the top frontend gap) |
| **Video playback authorization** | 🔴 **404 — launch blocker** |
| Profile update | 🔴 404 |
| Machine error codes (`error.code`) | 🔴 Not sent |
| Notifications / device info / Q&A / attachments | 🟡 404, UI reachable in release |
| Comments, discussions, certificates, device-change | 🟡 404, hidden in release (debug only) |
| Push delivery (FCM/APNs) | ⚪ Not built on either side |

---

## 2. The Complete Feature Matrix

Legend — **UI Status:** `Done` = built, routed, tested · `Partial` = built but
degraded/limited · `Missing` = no screen.
**Wired to Backend:** `Yes` = called against a live route · `404` = client calls
it, route does not exist · `No` = client has no HTTP call for it.

### A. Fully Wired & Working — the 18 delivered endpoints

All 18 confirmed live (`401`/`405`, never `404`) on `https://clinic.rcvryclub.tech/api`.

| # | Feature Name | UI Status | API Endpoint | Wired to Backend? | Notes |
|---|---|---|---|---|---|
| 1 | Login | Done | `POST /v1/auth/login` | **Yes** | Token read tolerantly from `token` / `access_token` / `auth_token` / `api_token` / `plain_text_token` at root, `data`, `auth`, `authorisation`, or `data.token_data`. Terminal statuses clear the token immediately. |
| 2 | Logout | Done | `POST /v1/auth/logout` | **Yes** | Local token is cleared regardless of the server's answer. |
| 3 | First-login password change | Done | `POST /v1/auth/initial-password` | **Yes** | Sends `current_password` + `password`. If the response rotates the token, the app adopts it at once. |
| 4 | Session restore + account gate | Done | `GET /v1/me` | **Yes** | `AuthGate`. Reads `status` and `password_changed_at`; `password_changed_at: null` ⇒ force change-password screen. 401/403 clears the token. |
| 5 | My learning tree | Done | `GET /v1/my-levels` | **Yes** | Single source of truth for the Home tab, Learning tab and Discussions tab. |
| 6 | Level details | Done | `GET /v1/levels/{level}` | **Yes** | Nested payload: level → `modules[]` → `lectures[]`. This is why no separate `levels/{id}/modules` call is needed. |
| 7 | Start level | Done | `POST /v1/levels/{level}/start` | **Yes** | **Must stay strictly idempotent: always `200`, never `201`**, same progress on every call. The app calls it every time a level is opened. |
| 8 | Level progress | Done | `GET /v1/levels/{level}/progress` | **Yes** | `data: null` = *not started* (a valid answer, not an error). `status: "completed"` drives the level-completion celebration screen. |
| 9 | Module details | Done | `GET /v1/modules/{module}` | **Yes** | Nested `lectures[]`. |
| 10 | Lecture details | Done | `GET /v1/lectures/{lecture}` | **Yes** | Consumes `has_video`, `has_quiz`, `quiz_assessment_id`, `attachments_count`, `resources[]`. |
| 11 | Lecture resource download | Done | `GET /v1/resources/{resource}/download` | **Yes** | Exchanges the resource id for a short-lived signed URL, opened in the system browser. A refusal is surfaced, never swallowed. |
| 12 | Assessment metadata | Done | `GET /v1/assessments/{assessment}` | **Yes** | Opened by `quiz_assessment_id` / `exam_assessment_id` / `final_exam_assessment_id` from the tree. |
| 13 | Start / resume attempt | Done | `POST /v1/assessments/{assessment}/attempts` | **Yes** | Resume is server-owned; the client never creates a second attempt locally. |
| 14 | Attempt state | Done | `GET /v1/attempts/{attempt}` | **Yes** | Drives the question runner and the countdown. |
| 15 | Save one answer | Done | `PUT /v1/attempts/{attempt}/answers/{question}` | **Yes** | Body `{ "selected_option_ids": [int] }`. Saved per question, not in bulk. |
| 16 | Submit attempt | Done | `POST /v1/attempts/{attempt}/submit` | **Yes** | |
| 17 | Attempt result | Done | `GET /v1/attempts/{attempt}/result` | **Yes** | Score/pass decision is read from the server; the client never computes it. |
| 18 | Attempt review | Done | `GET /v1/attempts/{attempt}/review` | **Yes** | Respects `REVIEW_NOT_AVAILABLE` when the policy forbids review. |

### B. UI Ready but Endpoint Missing (all verified `404`)

**B.1 — Reachable by a candidate in a release build right now.** These produce a
visible error or empty state on a shipped device.

| Feature Name | UI Status | API Endpoint | Wired? | Notes |
|---|---|---|---|---|
| **🔴 Video playback** | **Done** | `POST /v1/courses/{course}/lectures/{lecture}/playback-authorizations` | **404** | **THE LAUNCH BLOCKER.** The client's only source of a video source. ⚠️ **The `{course}` path segment carries the MODULE id** from the level tree (`DentalPlayerScreen` passes `moduleId` as `courseId`) — route accordingly, or tell us to change it. Response shape in [§3.1](#31-critical-blockers--required-to-launch). |
| Lecture watch progress (read) | Done | `GET /v1/courses/{course}/lectures/{lecture}/progress` | **404** | Called right after authorization. **Non-fatal:** the failure is swallowed and the app falls back to `resume_seconds` from the playback authorization. Does not block playback. |
| Lecture watch progress (write) | Done | `PUT /v1/courses/{course}/lectures/{lecture}/progress` | **404** | **Deliberately disabled for this release** by the product flag `lectureProgressTrackingEnabled = false` (`lecture_screens.dart:26`). Not required to launch. |
| Notification inbox | **Done** | `GET /v1/candidate/notifications` | **404** | Fully built: pagination, all/unread filter, read state, pull-to-refresh, retry. **Reachable from the Profile tab in release** → candidate sees an error state. |
| Notification detail / mark read | Done | `GET` + `PATCH /v1/candidate/notifications/{id}` | **404** | `PATCH` body `{ "read": true }`. |
| Notification preferences | Partial | `GET` + `PUT /v1/candidate/notification-preferences` | **404** | Called on every successful login in real mode. On failure the toggles become **read-only** (`canEdit == false`). Keys: `verification`, `lectures`, `quizzes`, `discussions`, `announcements` — all booleans. |
| Device info / active session | **Done** | `GET /v1/candidate/device` | **404** | **Reachable from the Profile tab in release** → error state. |
| Lecture Q&A ("Ask") | **Done** | `GET` + `POST /v1/lectures/{lecture}/questions` | **404** | **Reachable from the player in release.** Served by `PendingLectureAskRepository`: the list resolves to **empty** (no invented content), and **submit fails loudly** on purpose — a silent success would tell a candidate their question was sent when nothing left the device. `POST` body `{ "body": "..." }`. |
| Lecture attachments (PDF) | Done | `GET /v1/courses/{course}/lectures/{lecture}/attachments` | **404** | Reachable in release **whenever the delivered lecture payload reports `attachments_count > 0`**. Keep `attachments_count: 0` until this ships, or the button leads to a 404. |
| Attachment view URL | Done | `POST /v1/courses/{c}/lectures/{l}/attachments/{id}/view-url` | **404** | Expects `{ url, expires_at }`. |
| Academy announcement feed | Done | `GET /v1/candidate/announcements` | **404** | Served by `PendingAnnouncementsRepository` → resolves to an **empty list**, so the Discussions tab renders its genuine empty state. **No error shown, no fake content.** Read-only board by product decision (no tap target). |
| Support request | Done | `POST /v1/candidate/support-requests` | **404** | Body `{ subject, message }`. Must answer `{ ticket_id: string, status: string }` — both required, or the client raises `ServerFailure`. |
| Device reset request | Done | `POST /v1/candidate/device-reset-requests` | **404** | Body `{ reason }`. Must answer `{ request_id: string, status: string }`. |
| Profile completion gate | Done | `PATCH /v1/candidate/profile` (`address`, `country`, `city`) | **404** | Currently **unreachable in real mode by design** (`DeliveredFeatures.profileCompletionBlocks == false`) so an incomplete profile cannot trap the candidate behind a 404. |

**B.2 — Built, but compiled out of a release build** (`DeliveredFeatures.undeliveredVisible`
is false in release, so these routes are not even registered). No candidate can reach
them; they exist so the client can review the screens in debug.

| Feature Name | UI Status | API Endpoint | Wired? | Notes |
|---|---|---|---|---|
| Comments (lecture / module / course) | Done | `GET`+`POST /v1/{scope}/{id}/comments`, `POST .../{commentId}/replies` | **404** | `scope` ∈ `lectures` \| `modules` \| `courses`. |
| Module discussions | Done | `GET`+`POST /v1/modules/{id}/discussions`, `GET /{id}`, `POST /{id}/replies` | **404** | Separate from comments. |
| Certificates list | Done | `GET /v1/candidate/certificates` | **404** | |
| Certificate file | Done | `POST /v1/candidate/certificates/{id}/file-url` | **404** | |
| Unread notification count | Done | `GET /v1/candidate/notifications/unread-count` | **404** | Expects `{ count: int }`. |
| Mark all notifications read | Done | `POST /v1/candidate/notifications/read-all` | **404** | |
| Device change request | Done | `POST /v1/candidate/device-change-requests` | **404** | |
| Academy profile setup | Done | `GET /v1/candidate/account-flags` | **404** | **Superseded by `GET /v1/me`** — do not implement. |
| Module / level exam (legacy scoped) | Done | `/v1/{scope}/{id}/assessment{,/eligibility,/questions,/attempts}` | **404** | **Superseded by the delivered `/v1/assessments` + `/v1/attempts` lifecycle. Do not implement.** |

**B.3 — Defined in the contract, no runtime call site.** Typed transport exists in
`CandidateApiGateway`, but nothing in the shipping app invokes it. Zero priority
unless we agree to use it.

| Feature Name | UI Status | API Endpoint | Wired? | Notes |
|---|---|---|---|---|
| Candidate profile read | Missing (gate disabled) | `GET /v1/candidate/profile` | **404** | `refreshFromBackend()` is **deliberately never called** in real mode — a 404 here used to lock every tab. |
| Course entitlements | Missing (gate disabled) | `GET /v1/candidate/entitlements` | **404** | Same reason. `/v1/my-levels` already returns only what the candidate may see. |
| Course catalog (legacy) | Partial, release-redirected | `GET /v1/courses`, `/v1/courses/{id}`, `/v1/candidate/courses`, `/v1/courses/{id}/progress`, `/v1/courses/{id}/lectures`, `/v1/courses/{c}/lectures/{l}` | **404** | Legacy marketplace surface. `/course/**` is redirected to a maintenance screen in release. **Do not implement.** |
| Course-scoped lecture quiz | Partial, release-redirected | `GET /v1/courses/{c}/lectures/{l}/quiz`, `GET`+`POST .../quiz/attempts`, `GET .../attempts/{id}` | **404** | **Superseded by the delivered assessment lifecycle. Do not implement.** |
| Levels index | Missing | `GET /v1/levels` | **404** | No call site. `/v1/my-levels` is authoritative. |
| Level modules / module lectures | Missing | `GET /v1/levels/{id}/modules`, `GET /v1/modules/{id}/lectures` | **404** | **Not needed** — the delivered payloads are already nested. |
| Course announcements | Missing | `GET /v1/courses/{id}/announcements`, `/{id}` | **404** | Legacy. The candidate feed (B.1) replaces it. |
| Candidate settings | Missing | `GET` + `PATCH /v1/candidate/settings` | **404** | No screen reads it. |
| End backend session | Missing | `DELETE /v1/candidate/sessions/current` | **404** | `POST /v1/auth/logout` is used instead. |
| Push token registration | Missing | `POST /v1/candidate/push-tokens` | **404** | No FCM/APNs in the app yet — see §C. |
| Account deletion | Missing | `DELETE /v1/candidate/account` | **404** | Body `{ confirmation }`. No screen. |
| App version check | Missing | `GET /v1/app/version?platform=` | **404** | `VersionUpdateService` exists but is **not invoked at boot**; the `/update-required` screen is unreachable. |
| Verification document upload | Partial | `GET /v1/candidate/verification`, `POST`/`PUT /v1/candidate/verification/document` | **404** | Multipart upload with progress is implemented in `CandidateApiGateway`; the verification gate is disabled in real mode. |
| General password change | Missing | `POST /v1/auth/password` | **404** | **Superseded by `/v1/auth/initial-password`. Do not implement.** |

### C. Missing in Both UI & Backend

| Feature Name | UI Status | API Endpoint | Wired to Backend? | Notes |
|---|---|---|---|---|
| Push notification delivery | Missing | — | **No** | No FCM/APNs integration in the app (Firebase was removed from this project), and no delivery endpoint. Both sides needed; out of scope for launch. |
| Self-service sign-up | Missing | — | **No** | Deliberate: accounts are administrator-issued. `/signup` is retained only for old deep links; `LaravelAuthDataSource.signUp` returns `FeatureNotSupportedFailure` with **no HTTP call**. |
| Forgot password / reset password | Screens exist, stubbed | — | **No** | `forgotPassword`, `resetPassword`, `resendVerificationEmail` all return `FeatureNotSupportedFailure` locally — no network call is made. **A product decision is needed before any backend work.** |
| Email verification | Screen exists, stubbed | — | **No** | Same as above. |
| Announcement detail screen | Missing | — | **No** | `AppRoutes.dentalAnnouncements` / `dentalAnnouncementDetail` are declared but **never registered in the router** (dead constants). The board is read-only by product decision. |
| Certificate issuance / admin flow | Missing | — | **No** | The candidate-side list and viewer exist (B.2); nothing defines how a certificate is produced. |
| Payments / checkout | Legacy mock, release-redirected | — | **No** | Mock-only screens; `/course/**` redirects to maintenance in release. Out of scope. |

---

## 3. The Backend Action List

### 3.1 Critical Blockers — required to launch

- [ ] **🔴 1. `POST /v1/courses/{course}/lectures/{lecture}/playback-authorizations`**
  — **nothing can be watched without this.** It is the client's only source of a
  video source; the delivered `GET /v1/lectures/{id}` carries `has_video` but no
  video id or URL.
  - ⚠️ **ID semantics:** the app sends the **module id** in the `{course}` segment
    (`DentalPlayerScreen` passes `moduleId` as `courseId`). Either route on the
    module id, or tell us and we will change the client.
  - **Required response fields** (strictly validated — a wrong type produces a
    `ServerFailure` and an error screen, not content):

    ```jsonc
    {
      "data": {
        "expires_at": "2026-11-22T18:40:00Z",   // required, ISO-8601, must be in the future
        "resume_seconds": 0,                     // required, int >= 0
        "session_id": "sess_abc",                // optional, string
        "provider": {                            // required
          "type": "youtube",                     // "youtube" | "protected_hls"
          "video_id": "dQw4w9WgXcQ"              // youtube: exactly 11 chars [A-Za-z0-9_-]
          // "manifest_url": "https://…/x.m3u8"  // protected_hls: https URL instead
        },
        "completion_policy": {                   // optional
          "minimum_watched_ratio": 0.9,
          "allow_seeking": true
        }
      }
    }
    ```

  - A flat form is also accepted: `provider: "youtube"` + top-level `video_id`,
    or `provider: "protected_hls"` + `playback_url` / `manifest_url`.
  - Return **`410`** or `error.code: "PLAYBACK_AUTHORIZATION_EXPIRED"` when a
    signed URL has expired — the client re-requests automatically.
  - Lectures are hosted as unlisted YouTube videos, so `type: "youtube"` is
    treated as production content (not gated behind any debug flag).

- [ ] **🔴 2. `PATCH /v1/candidate/profile`** — profile update. Needed for the
  Edit Profile screen and the profile-completion gate. Accepts
  `address`, `country`, `city` (all nullable) and, for the full form,
  `name`, `phone`, `education`. Must answer the profile object including
  `is_newly_registered` and `profile_complete` as **booleans**.

- [ ] **🔴 3. Send machine error codes in `error.code`.** The live envelope is
  currently `{"message": "...", "error": null}` — **no codes at all**. The client
  treats a recognised code as authoritative over the HTTP status; without it, a
  bare `403` becomes a generic "Forbidden" message instead of reaching the right
  screen. Codes the app acts on by name:
  `ACCOUNT_SUSPENDED`, `DEVICE_RESET_REQUIRED`, `PASSWORD_CHANGE_REQUIRED`,
  `LEVEL_NOT_AVAILABLE`, `LEVEL_ACCESS_DENIED`, `CONTENT_NOT_AVAILABLE`,
  `ASSESSMENT_NOT_AVAILABLE`, `UNAUTHENTICATED`,
  `PLAYBACK_AUTHORIZATION_EXPIRED`, `REVIEW_NOT_AVAILABLE`.
  Please confirm whether `/v1/me` currently returns `403` +
  `PASSWORD_CHANGE_REQUIRED` for a pending account, or `200` with
  `password_changed_at: null` — **the app supports both, but only if one of them
  is actually sent.**

- [ ] **✅ 4. TLS certificate — RESOLVED, no action needed.** Verified live:
  `CN=clinic.rcvryclub.tech`, `SAN: DNS:clinic.rcvryclub.tech`, Let's Encrypt,
  `notBefore 2026-11-04`, `notAfter 2027-02-02`. Plain `curl` (no `-k`) now
  completes the handshake. **Please keep the renewal covering this exact
  hostname** — if the SAN ever drops it, every device build breaks instantly and
  the app will not ship a certificate-bypass callback.

- [ ] **🟡 5. Hide the four reachable-but-404 entry points, or ship their
  endpoints.** Until then a shipped candidate hits an error or empty state in:
  notification inbox, device info, lecture Q&A, lecture attachments. **The
  cheapest single fix:** keep `attachments_count: 0` in the lecture payload (it
  hides the attachments button), and tell us to hide the other three — we can do
  that in one commit. Otherwise deliver:
  `GET /v1/candidate/notifications`, `GET /v1/candidate/device`,
  `GET`+`POST /v1/lectures/{id}/questions`.

### 3.2 Secondary Features — nice to have, not launch-blocking

- [ ] `GET` + `PUT /v1/candidate/notification-preferences` — otherwise the
  preference toggles are permanently read-only.
- [ ] `GET /v1/candidate/announcements` — the announcement board currently shows
  a clean empty state (no error), so this is safe to defer.
- [ ] `POST /v1/candidate/support-requests` → `{ ticket_id, status }`.
- [ ] `POST /v1/candidate/device-reset-requests` → `{ request_id, status }`.
- [ ] Lecture attachments: `GET .../attachments` and
      `POST .../attachments/{id}/view-url` → `{ url, expires_at }`.
- [ ] Lecture watch progress: `GET` (optional — already degrades gracefully) and
      `PUT` (currently disabled by product flag).
- [ ] Comments and module discussions (debug-only screens — no candidate impact).
- [ ] Certificates: `GET /v1/candidate/certificates`,
      `POST /v1/candidate/certificates/{id}/file-url`.
- [ ] Notification extras: `unread-count`, `read-all`.
- [ ] `POST /v1/candidate/device-change-requests`.
- [ ] `GET /v1/app/version?platform=` for forced-update support (the client
      currently never calls it — we would wire it on request).
- [ ] **Minor robustness:** a request without `Accept: application/json` returns
      **`500 {"message":"Server Error"}"` instead of `401`. The app always sends the
      header so it is unaffected, but this will confuse anyone testing with a
      browser or bare `curl`.

### 3.3 Explicitly DO NOT implement

These paths exist in the client contract only as superseded proposals or legacy
surfaces. Building them is wasted work:

`GET /v1/candidate/account-flags` · `POST /v1/auth/password` ·
`/v1/{scope}/{id}/assessment*` (legacy scoped assessments) ·
`/v1/courses/**` and `/v1/candidate/courses` (legacy catalog) ·
`/v1/courses/{c}/lectures/{l}/quiz*` · `GET /v1/levels` (index) ·
`GET /v1/levels/{id}/modules` · `GET /v1/modules/{id}/lectures` ·
`DELETE /v1/candidate/sessions/current` · `GET`/`PATCH /v1/candidate/settings`.

### 3.4 Ten response-shape rules that break the app

Unchanged from `backend/API_CONTRACT.md`, repeated because each one causes an
error screen rather than degraded content — the DTO layer is **strict**:

1. `id` returned as a number instead of a string → `'id' => (string) $this->id`.
2. `simplePaginate()` instead of `paginate()` → `meta.last_page` / `total` missing.
3. `401` where `403` belongs → the candidate is signed out mid-session.
4. `is_newly_registered` or `profile_complete` missing / not boolean on the profile.
5. `completed` missing from a lecture, or `entitlement_status` missing from a course.
6. `POST /v1/levels/{id}/start` answering `201` instead of `200`, or not idempotent.
7. `GET /v1/levels/{id}/progress` returning `404` instead of `data: null` for
   "not started".
8. `expires_at` / `resume_seconds` missing or wrongly typed on a playback
   authorization.
9. A YouTube `video_id` that is not exactly 11 characters of `[A-Za-z0-9_-]`.
10. Error payloads with no `error.code` for the ten codes listed in §3.1 item 3.

---

## 4. Frontend Status

**Verified at the time of this report:** `flutter analyze` → **0 issues**;
`flutter test` → **352 / 352 passing** (63 test files).

What the Flutter team completed in the recent sessions:

- **Connected all 18 delivered endpoints end to end** — auth, the learning tree,
  resource downloads, and the complete assessment attempt lifecycle — through a
  single `ApiContract` (75 path members), a single `BackendApiClient`, and a
  single error authority (`ApiErrorMapper`).
- **Fixed the home-tab navigation gap.** This was previously the largest
  frontend blocker: the main tabs pointed at an older parallel surface, leaving
  the new level flow unreachable. All three content tabs now read
  `GET /v1/my-levels` and every row opens `LevelDetailsScreen`, which issues the
  idempotent `POST /v1/levels/{id}/start`. There is now exactly **one** learning
  surface in the app.
- **Fixed ID handling.** Every path segment is validated against
  `ApiContract.isValidResourceId` before a request is built, string/int `id`
  tolerance was added across the DTO layer, and `quiz_assessment_id` /
  `exam_assessment_id` / `final_exam_assessment_id` now resolve with a documented
  fallback to `assessment_id`.
- **Fixed boolean and envelope handling.** `has_video`, `has_quiz`, `locked`,
  `completed`, `profile_complete`, `is_newly_registered` are parsed strictly with
  explicit defaults; `apiData` / `apiList` / `ApiPage.parse` normalise wrapped and
  unwrapped envelopes; `GET /v1/levels/{id}/progress` treats `data: null` as
  "not started" rather than an error. Covered by `api_shape_tolerance_test.dart`.
- **Rebuilt `AuthGate`** around `GET /v1/me` as the single account gate: initial
  password, suspension, and device binding each own a terminal screen with no
  misleading retry, and the two 404-dependent gates
  (`profileCompletionBlocks`, `candidateStateBlocks`) were switched **off** in
  real mode — previously a 404 on `/v1/candidate/profile` locked every tab.
- **Built the lecture player end to end** — YouTube IFrame + protected HLS,
  resume position, expiry timer with re-authorization, screen-capture blocking,
  lifecycle pause, fullscreen lease, lecture-to-lecture navigation, and a durable
  per-account progress outbox. It is waiting only on the playback-authorization
  endpoint.
- **Made every undelivered feature fail safely.** `DeliveredFeatures` compiles
  mock-backed routes out of release builds; `PendingAnnouncementsRepository` and
  `PendingLectureAskRepository` answer with **empty lists instead of fixtures**,
  and Q&A submission **fails loudly** rather than faking a send. No candidate can
  ever see content no administrator wrote.
- **Localisation and theming** — full `en` / `ar` coverage via
  `easy_localization`; forced light mode and English with a light splash on both
  platforms.

### Frontend items still open (our side, not yours)

- Decide whether to hide the four reachable-but-404 entry points (§3.1 item 5) or
  wait for their endpoints — **needs a product call, then one commit.**
- `AppRoutes.dentalAnnouncements` / `dentalAnnouncementDetail` are dead
  constants with no registered route — remove or wire.
- `VersionUpdateService` and the `/update-required` screen exist but are never
  invoked at boot — wire once `GET /v1/app/version` exists.
- Decide the product direction for forgot-password / email verification before
  any backend work is requested.
- Stale internal docs: `backend/README.md` and
  `docs/PROJECT_STATUS_AND_HANDOFF.md` still claim "4 endpoints live" and a
  broken TLS certificate. **This report supersedes both.**

---

## Appendix A — Raw live probe results

Executed 2026-11-22 against `https://clinic.rcvryclub.tech/api` with
`Accept: application/json` and no bearer token.
`401` = route exists (auth required) · `405` = route exists (different verb) ·
`404` = **route does not exist**.

**Delivered — all 18 present:**

```
405  /v1/auth/login                      405  /v1/auth/logout
405  /v1/auth/initial-password            401  /v1/me
401  /v1/my-levels                        401  /v1/levels/{id}
405  /v1/levels/{id}/start                401  /v1/levels/{id}/progress
401  /v1/modules/{id}                     401  /v1/lectures/{id}
401  /v1/resources/{id}/download          401  /v1/assessments/{id}
405  /v1/assessments/{id}/attempts        401  /v1/attempts/{id}
405  /v1/attempts/{id}/answers/{q}        405  /v1/attempts/{id}/submit
401  /v1/attempts/{id}/result             401  /v1/attempts/{id}/review
```

**Not delivered — every one returned `404`:**

```
/v1/levels                                /v1/levels/{id}/modules
/v1/candidate/profile                     /v1/candidate/entitlements
/v1/candidate/courses                     /v1/candidate/settings
/v1/candidate/notifications               /v1/candidate/notifications/unread-count
/v1/candidate/notification-preferences    /v1/candidate/announcements
/v1/candidate/certificates                /v1/candidate/device
/v1/candidate/device-change-requests      /v1/candidate/device-reset-requests
/v1/candidate/push-tokens                 /v1/candidate/support-requests
/v1/candidate/account                     /v1/candidate/account-flags
/v1/candidate/sessions/current            /v1/candidate/verification
/v1/app/version                           /v1/auth/password
/v1/courses                               /v1/courses/{id}
/v1/courses/{id}/lectures                 /v1/courses/{c}/lectures/{l}
/v1/courses/{c}/lectures/{l}/playback-authorizations      ← launch blocker
/v1/courses/{c}/lectures/{l}/progress     /v1/courses/{c}/lectures/{l}/quiz
/v1/courses/{c}/lectures/{l}/attachments  /v1/lectures/{id}/questions
/v1/lectures/{id}/comments                /v1/modules/{id}/discussions
/v1/modules/{id}/lectures
```

**TLS certificate (verified):**

```
subject = CN=clinic.rcvryclub.tech
issuer  = C=US, O=Let's Encrypt, CN=YE2
SAN     = DNS:clinic.rcvryclub.tech
notBefore = Nov  4 19:08:59 2026 GMT
notAfter  = Feb  2 19:08:58 2027 GMT
```

**Live error envelope (note the absent machine code):**

```
POST /v1/auth/login  (invalid credentials)  → 422
{"message":"The selected email is invalid.","error":{"email":["The selected email is invalid."]}}

GET /v1/me  (no token, with Accept header)  → 401
{"message":"Unauthenticated.","error":null}

GET /v1/me  (no token, WITHOUT Accept header) → 500
{"message":"Server Error","error":null}
```

---

## Appendix B — Headers the app sends on every API request

Attached by `AuthTokenInterceptor`, **only** to the exact configured HTTPS origin:

| Header | Value |
|---|---|
| `Authorization` | `Bearer <token>` (when a token is stored) |
| `X-Device-Id` | Stable per-installation identifier |
| `X-Device-Platform` | `ios` / `android` |
| `X-Installation-Secret` | Per-installation secret; the request is **rejected locally** if it is invalid |
| `Accept` | `application/json` (always) |
| `Content-Type` | `application/json` |

`x-request-id` is read back from responses and attached to every typed failure
for correlation — please set it if you can.

---

## Source of truth for this report

| What | Where |
|---|---|
| Endpoint paths (single source) | `lib/src/services/api/api_contract.dart` (75 path members) |
| Delivered-vs-proposed flag | `lib/src/config/delivered_features.dart` |
| Strict response validation | `lib/src/services/api/api_dto.dart`, `academy_dto.dart`, `auth_dto.dart` |
| Verbs, bodies, query params | `candidate_api_gateway.dart`, `auth_api_service.dart`, `learning_api_service.dart`, `assessment_api_service.dart` |
| Repository wiring (real vs mock vs pending) | `lib/src/shared/wrappers/state_wrapper.dart` |
| Release route gating | `lib/src/routing/app_router.dart`, `app_routes.dart`, `route_access.dart` |
| Error code → failure → destination | `lib/src/utils/api_error_mapper.dart` |
| Headers | `lib/src/middleware/auth_token_interceptor.dart` |
| Full field-level contract + examples | `backend/API_CONTRACT.md`, `backend/openapi.yaml`, `backend/examples/` |

> Anything unclear in this contract: talk to the Flutter team **before**
> implementing it. That is far cheaper than discovering a response-shape
> mismatch on a device.
