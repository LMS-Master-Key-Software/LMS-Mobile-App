# Master Key Academy — API contract for the Laravel developer

Every endpoint below is **PROPOSED**: the Flutter app is fully built against it
and runs today on JSON fixtures. The examples are copied verbatim from
`assets/mock_api/*.json`, which are the files the app actually parses, so what
you return must match them field for field.

> Auth endpoints that already exist (`/v1/auth/login`, `/v1/auth/logout`,
> `/v1/auth/initial-password`, `/v1/me`) are specified in
> [`../backend/API_CONTRACT.md`](../backend/API_CONTRACT.md) and
> [`../backend/openapi.yaml`](../backend/openapi.yaml). This file covers the
> features added on top.

---

## Switch-over (5 lines)

1. Set `API_BASE_URL=https://<host>/api` and `API_MODE=real` in `.env`.
2. Rebuild — `AppConfig.apiRuntime` then selects every `Api*Repository` instead of every `Mock*Repository`; no code changes.
3. A release build can never use mock data: `ApiRuntime` refuses mock mode outside debug and `MockApi.isAvailable` is false in release.
4. To exercise a failure path while still on fixtures: `--dart-define=MOCK_BEHAVIOR=locked|empty|validation|network|server|device_conflict|slow`.
5. If a response shape differs from this file, fix it here first — the DTO tests in `test/academy_dto_fixture_test.dart` run against these fixtures.

---

## 1. Conventions

### Envelopes

Single resource: `{ "data": { ... } }` · Collection: `{ "data": [ ... ], "meta": { ... } }`

```json
{ "data": [], "meta": { "current_page": 1, "last_page": 1, "per_page": 20, "total": 0 } }
```

`meta.current_page`, `meta.last_page` and `meta.total` are **required** on every
paginated response (`current_page >= 1`, `last_page >= current_page`,
`total >= 0`). Use `->paginate()`; `simplePaginate()` omits those keys and the
client rejects the page.

### Headers on every request

| Header | Value |
|---|---|
| `Authorization` | `Bearer <Firebase ID token>` |
| `X-Installation-Secret` | 64 lowercase hex, per installation |
| `X-Device-Id` | 64 lowercase hex, per installation — bind it to the account |
| `X-Device-Platform` | `android`, `iOS`, `web`, `macOS`, … (Dart `TargetPlatform.name`) |
| `X-Request-Id` | opaque; please echo as the `x-request-id` response header |

All attached by the existing `AuthTokenInterceptor` — nothing new is needed on
the client side.

### Errors

```json
{ "message": "Human readable reason.",
  "error":   { "code": "MACHINE_CODE" },
  "errors":  { "field": ["validation detail"] },
  "request_id": "..." }
```

| Status | Meaning in the app |
|---|---|
| `401` | **Clears the token and signs the user out.** Only for a bad/expired token |
| `403` | Not permitted — session survives. Use for locked content and device conflicts |
| `404` | Not found |
| `409` | Conflict (e.g. a device change request is already open) |
| `422` | Validation — rendered inline on the form |
| `429` | Throttled |
| `5xx` | Generic server message + retry |

Recognised codes: `PASSWORD_CHANGE_REQUIRED`, `CONTENT_LOCKED`,
`DEVICE_SESSION_CONFLICT`, `PLAYBACK_AUTHORIZATION_EXPIRED`,
`ASSESSMENT_NOT_ELIGIBLE`, `ATTEMPT_LIMIT_REACHED`, `ATTEMPT_EXPIRED`,
`ATTEMPT_ALREADY_SUBMITTED`, `REVIEW_NOT_AVAILABLE`.

### Types that bite

- **Every `id` is a JSON string** — `'id' => (string) $this->id`.
- Integers are integers (`"1"` is tolerated for `duration_seconds` only).
- Booleans are real booleans.
- Timestamps are ISO-8601 (`DateTime.parse`-able).
- Unknown enum values are tolerated and degrade to a safe default — adding a new
  `lock_reason` will not crash old clients, but it will read as "locked" with a
  generic message.

---

## 2. First login and profile

### `GET /v1/candidate/account-flags`

Drives the first-login gate.

```json
{
  "data": {
    "is_newly_registered": true,
    "password_change_required": true,
    "profile_complete": false,
    "password_changed_at": null
  }
}
```

`is_newly_registered` and `password_change_required` are **required booleans**.
While `password_change_required` is true the app shows only the password screen.

### `POST /v1/auth/password`

```json
{ "current_password": "...", "password": "...", "password_confirmation": "..." }
```

`200` → `{ "data": { "message": "Password updated." } }` (body unused) ·
`422` → validation bag · After success, `account-flags` must report
`password_change_required: false` and set `password_changed_at`.

### `GET /v1/candidate/profile`

```json
{
  "data": {
    "id": "cand_1042",
    "name": "Kareem Emad",
    "email": "kareem@example.com",
    "profile_complete": false,
    "phone": "+201234567890",
    "address": null,
    "country": null,
    "city": null,
    "education": "BDS, 2024",
    "photo_url": null,
    "assigned_level_id": "lvl_1"
  }
}
```

`address`, `country`, `city`, `phone`, `education`, `photo_url` are nullable.

### `PATCH /v1/candidate/profile`

```json
{ "name": "...", "phone": "...", "address": "...", "country": "...", "city": "...", "education": "..." }
```

**`email` is never sent and must be rejected if present** — it is immutable and
shown read-only in the UI. Returns the updated profile in the same shape.
Set `profile_complete` to true once your required fields are filled; the app
uses that flag, it does not compute completeness itself.

---

## 3. My Learning

### `GET /v1/candidate/learning`

The whole tree in one call. **The lock state is server-owned** — the client
never computes it.

```json
{
  "data": [
    {
      "id": "lvl_1",
      "number": 1,
      "title": "Level 1 — Foundations",
      "description": "Core concepts for fellowship preparation.",
      "locked": false,
      "lock_reason": "none",
      "completed_modules": 1,
      "total_modules": 2,
      "has_final_exam": true,
      "modules": [
        {
          "id": "mod_foundations",
          "title": "Dental Foundations",
          "description": "Oral anatomy and infection prevention.",
          "locked": false,
          "lock_reason": "none",
          "completed_lectures": 2,
          "total_lectures": 2,
          "has_exam": true,
          "lectures": [
            {
              "id": "lec_anatomy",
              "title": "Oral anatomy and landmarks",
              "locked": false,
              "lock_reason": "none",
              "completed": true,
              "duration_seconds": 1320,
              "has_video": true,
              "has_quiz": true,
              "attachments_count": 2
            }
          ]
        }
      ]
    },
    {
      "id": "lvl_2",
      "number": 2,
      "title": "Level 2 — Clinical Practice",
      "locked": true,
      "lock_reason": "level_not_reached",
      "completed_modules": 0,
      "total_modules": 2,
      "has_final_exam": true,
      "modules": []
    }
  ]
}
```

`lock_reason` ∈ `none` · `not_entitled` · `level_not_reached` ·
`previous_incomplete` · `expired`. A locked level may send `modules: []`.

### `GET /v1/modules/{module}`

One module in the shape nested above (`{ "data": { ... } }`).

---

## 4. Lecture PDF attachments

### `GET /v1/courses/{course}/lectures/{lecture}/attachments`

```json
{
  "data": [
    {
      "id": "att_anatomy_notes",
      "title": "Oral anatomy — lecture notes",
      "mime_type": "application/pdf",
      "size_bytes": 184320,
      "page_count": 6,
      "downloadable": false
    }
  ],
  "meta": { "current_page": 1, "last_page": 1, "per_page": 20, "total": 1 }
}
```

### `POST /v1/courses/{course}/lectures/{lecture}/attachments/{attachment}/view-url`

Mints a **short-lived signed URL**; the app downloads the bytes and renders them
in-app without writing to disk.

```json
{
  "data": {
    "url": "https://cdn.example.com/secure/att_anatomy_notes.pdf?token=...",
    "expires_at": "2026-11-06T10:05:00Z"
  }
}
```

Must be `https`. Keep the expiry in minutes. `403` when the lecture is locked.

> The mock fixture uses the reserved host `mock.local`, which the client
> resolves from a bundled sample PDF. Any real `https` host works unchanged.

---

## 5. Comments

`{scope}` is `lectures`, `modules` or `courses`.

### `GET /v1/{scope}/{id}/comments`

```json
{
  "data": [
    {
      "id": "cmt_1",
      "body": "Is the lingual surface always the one facing the tongue?",
      "author_name": "Sara M.",
      "author_photo_url": null,
      "moderation_status": "approved",
      "created_at": "2026-11-02T10:12:00Z",
      "is_mine": false,
      "is_instructor": false,
      "parent_id": null,
      "replies": [
        {
          "id": "cmt_1_r1",
          "body": "Yes. For molars it is often called the palatal surface.",
          "author_name": "Dr. Omar",
          "moderation_status": "approved",
          "created_at": "2026-11-02T11:40:00Z",
          "is_mine": false,
          "is_instructor": true,
          "parent_id": "cmt_1",
          "replies": []
        }
      ]
    }
  ],
  "meta": { "current_page": 1, "last_page": 1, "per_page": 20, "total": 1 }
}
```

`moderation_status` ∈ `pending` · `approved` · `rejected`. Return the
candidate's **own** pending comments (so they see their submission) but never
another candidate's.

### `POST /v1/{scope}/{id}/comments` → `{ "body": "..." }`
### `POST /v1/{scope}/{id}/comments/{comment}/replies` → `{ "body": "..." }`

Both return the created comment in the single-resource envelope, normally with
`moderation_status: "pending"`.

---

## 6. Module discussions

Separate from comments: threads with a title, owned by a module.

### `GET /v1/modules/{module}/discussions`

```json
{
  "data": [
    {
      "id": "dsc_1",
      "title": "Study plan for the module exam",
      "body": "How are you all splitting the two lectures before the exam?",
      "author_name": "Mahmoud A.",
      "moderation_status": "approved",
      "created_at": "2026-11-01T09:00:00Z",
      "replies_count": 2,
      "is_mine": false,
      "resolved": false,
      "replies": []
    }
  ],
  "meta": { "current_page": 1, "last_page": 1, "per_page": 20, "total": 1 }
}
```

### `GET /v1/modules/{module}/discussions/{id}`

Same object with `replies` populated (each reply uses the comment shape).

### `POST /v1/modules/{module}/discussions` → `{ "title": "...", "body": "..." }`
### `POST /v1/modules/{module}/discussions/{id}/replies` → `{ "body": "..." }`

---

## 7. Candidate assessments — attempt-scoped contract

The Flutter app now uses the attempt-scoped assessment contract below. The older
`/v1/{scope}/{id}/assessment/*` endpoints are retained only as a legacy
compatibility path; new assessments must use these routes.

### Assessment identity

Assessment ids must be discoverable before the app can open one:

| Source | Required field | Accepted fallback |
|---|---|---|
| `GET /v1/candidate/learning` → level | `final_exam_assessment_id` | `assessment_id` |
| `GET /v1/candidate/learning` → module | `exam_assessment_id` | `assessment_id` |
| Lecture list/detail | `quiz_assessment_id` | `assessment_id` |

Assessment and attempt ids are JSON strings. Question ids and option ids in the
new contract are integers; the example below uses numeric ids because the client
keys answer payloads on them.

### `GET /v1/assessments/{assessment}`

```json
{
  "data": {
    "id": "9",
    "title": "Level 1 final exam",
    "type": "level_final",
    "duration_minutes": 45,
    "pass_score": "70.00",
    "attempts_used": 1,
    "attempts_remaining": null,
    "can_start": true,
    "last_attempt_id": "55",
    "review_policy": "after_pass_or_exhausted"
  }
}
```

`type` is `lecture_quiz`, `module_exam`, or `level_final`.
`attempts_remaining: null` means **unknown**, not unlimited. `can_start` is the
server's authorization decision; the client does not infer it from the numeric
fields. `review_policy` is `after_pass_or_exhausted` or `never`.

### `POST /v1/assessments/{assessment}/attempts`

Idempotent start/resume. Return the existing `in_progress` attempt when one
exists, otherwise create one. `200` for resume and `201` for a new attempt are
both accepted.

```json
{
  "data": {
    "id": "55",
    "assessment_id": "9",
    "status": "in_progress",
    "started_at": "2026-11-09T10:00:00Z",
    "expires_at": "2026-11-09T10:45:00Z",
    "submitted_at": null,
    "graded_at": null,
    "questions": [
      {
        "id": "snapshot-1",
        "question_id": 77,
        "prompt": "Which tooth surface faces the tongue?",
        "options": [
          { "id": 101, "label": "Lingual" },
          { "id": 102, "label": "Buccal" }
        ]
      }
    ],
    "answers": [
      { "question_id": 77, "selected_option_ids": [101] }
    ]
  }
}
```

`questions[].id` is the immutable attempt-snapshot id. `question_id` is the
original question id and **must be present**; all answer URLs and answer maps
use `question_id`, never the snapshot id. Never include correctness fields or
correct answers in this payload. `expires_at: null` means untimed.

If the attempt is already submitted, return the submitted attempt so the client
can route to the result screen. Do not create a second attempt.

### `GET /v1/attempts/{attempt}`

Returns the same attempt object. This is the authoritative reload after resume,
timeout, or a stale attempt view.

### `PUT /v1/attempts/{attempt}/answers/{question}`

```json
{ "selected_option_ids": [123] }
```

`question` is the original `questions[].question_id`. The app is single-choice
today, so the array contains exactly one option id. A 2xx response body is
ignored. Answers remain editable until submit; `409 ATTEMPT_ALREADY_SUBMITTED`
after submission.

### `POST /v1/attempts/{attempt}/submit`

Idempotent. The client sends no answers here; the server grades the persisted
answers. A 2xx body is ignored. Calling submit again must not create another
attempt or fail destructively. `expires_at` is authoritative: the client
auto-submits when it passes, but the server must also reject late answer writes
and grade the last persisted answers.

### `GET /v1/attempts/{attempt}/result`

```json
{
  "data": {
    "attempt_id": "55",
    "status": "graded",
    "passed": true,
    "percentage": "87.50",
    "score": 7,
    "total": 8,
    "pass_score": "70.00",
    "submitted_at": "2026-11-09T10:40:00Z",
    "graded_at": "2026-11-09T10:40:02Z",
    "certificate_id": "cert_lvl_1",
    "review_available": true
  }
}
```

Grading and the pass decision are server-owned. `percentage` may be a JSON
string or number. `review_available` is the server's final decision; the client
also handles a locked review response.

### `GET /v1/attempts/{attempt}/review`

```json
{
  "data": {
    "attempt_id": "55",
    "review_policy": "after_pass_or_exhausted",
    "questions": [
      {
        "question_id": 77,
        "prompt": "Which tooth surface faces the tongue?",
        "selected_option_ids": [101],
        "correct_option_ids": [101],
        "is_correct": true,
        "explanation": "The lingual surface faces the tongue.",
        "options": [
          { "id": 101, "label": "Lingual", "is_correct": true },
          { "id": 102, "label": "Buccal", "is_correct": false }
        ]
      }
    ]
  }
}
```

Correct answers may be revealed **only** here, and only when policy allows.
When review is locked return:

```json
{
  "message": "Review is not available for this attempt.",
  "error": { "code": "REVIEW_NOT_AVAILABLE" }
}
```

with status `409`. The app renders a locked state, not an error or a result.

### Assessment error codes

| Code | Meaning |
|---|---|
| `ASSESSMENT_NOT_ELIGIBLE` | Candidate is not authorized to start |
| `ATTEMPT_LIMIT_REACHED` | No attempts remain / cooldown active |
| `ATTEMPT_EXPIRED` | Server deadline passed; answers are locked |
| `ATTEMPT_ALREADY_SUBMITTED` | Attempt is no longer editable |
| `REVIEW_NOT_AVAILABLE` | Review policy forbids access; render locked |

Add these to the recognised codes in section 1. Existing HTTP semantics apply:
`403` for authorization, `404` for missing resources, `409` for lifecycle
conflicts, `429` for throttling, and `5xx` for retryable failures.

### Non-negotiable backend rules

1. Start and submit are idempotent.
2. Never reveal correct answers in assessment or attempt responses.
3. Use `question_id` for answer storage, not the snapshot id.
4. Treat `expires_at` as authoritative for both answer writes and grading.
5. `attempts_remaining: null` is unknown authorization, not unlimited.
6. Review is allowed only under the assessment's `review_policy`.
7. Enforce active enrollment in the level that owns the assessment.

---

## 8. Certificates

### `GET /v1/candidate/certificates`

```json
{
  "data": [
    {
      "id": "cert_mod_foundations",
      "title": "Dental Foundations",
      "scope_label": "Module certificate",
      "status": "issued",
      "serial": "MKA-2026-000481",
      "issued_at": "2026-11-04T12:00:00Z",
      "downloadable": true
    },
    {
      "id": "cert_lvl_1",
      "title": "Level 1 — Foundations",
      "scope_label": "Level certificate",
      "status": "pending",
      "serial": null,
      "issued_at": null,
      "downloadable": false
    }
  ],
  "meta": { "current_page": 1, "last_page": 1, "per_page": 20, "total": 2 }
}
```

`status` ∈ `issued` · `pending` · `not_earned` · `revoked`.

### `POST /v1/candidate/certificates/{id}/file-url`

Same signed-URL shape as attachments (`url` + `expires_at`).

---

## 9. Notifications

### `GET /v1/candidate/notifications`

```json
{
  "data": [
    {
      "id": "ntf_1",
      "title": "Module exam unlocked",
      "body": "You can now take the Dental Foundations exam.",
      "category": "quizzes",
      "read_at": null,
      "created_at": "2026-11-06T07:30:00Z"
    }
  ],
  "meta": { "current_page": 1, "last_page": 1, "per_page": 20, "total": 1 }
}
```

Read state is **`read_at`, not a boolean**: `read = read_at != null`.
`category` should match the notification-preference keys
(`verification`, `lectures`, `quizzes`, `discussions`, `announcements`).

### `GET /v1/candidate/notifications/unread-count` → `{ "data": { "unread_count": 2 } }`
### `PATCH /v1/candidate/notifications/{id}` → `{ "read": true }` (2xx is enough)
### `POST /v1/candidate/notifications/read-all` → 2xx

---

## 10. Device change and session conflict

### `GET /v1/candidate/device`

```json
{
  "data": {
    "bound_to_this_device": true,
    "device_name": "iPhone 16e",
    "bound_at": "2026-10-01T08:00:00Z",
    "open_request": null
  }
}
```

When the incoming `X-Device-Id` is not the bound one, either return
`bound_to_this_device: false` here, or answer protected endpoints with:

```json
{ "message": "This account is already active on another device.",
  "error": { "code": "DEVICE_SESSION_CONFLICT" } }
```

with **403** (never 401 — that would sign the candidate out instead of showing
the device screen).

### `POST /v1/candidate/device-change-requests` → `{ "reason": "..." }`

```json
{
  "data": {
    "id": "dcr_01JBXD",
    "status": "pending",
    "reason": "I replaced my phone.",
    "requested_at": "2026-11-06T08:00:00Z",
    "decided_at": null,
    "reviewer_note": null
  }
}
```

`status` ∈ `none` · `pending` · `approved` · `rejected`. `409` when a request is
already open. Approval is an administrator action — the app never resets a
device itself.

---

## 11. Product decisions still open

These block nothing in the client (it reads whatever the server sends) but they
need an answer before the backend is built:

1. **Entitlement granularity — level or course?** The app currently reads
   per-course entitlements (`/v1/candidate/entitlements`) *and* a per-level lock
   in `/v1/candidate/learning`. Decide which one is authoritative so the two
   cannot disagree.
2. **Exam pass score and retries.** `pass_score`, `attempts_allowed`,
   `time_limit_minutes` and any cooldown (`next_attempt_at`) are returned per
   assessment. Are they global policy, per level, or per exam? Is a passed exam
   re-takeable?
3. **Are PDF downloads allowed at all?** The contract has `downloadable` per
   attachment and the app currently only views in-app. If downloads are never
   allowed, drop the flag; if they are, say whether the signed URL may be shared.
4. **Device change approval.** Who approves, within what SLA, and does approval
   immediately invalidate the old device's token or only on its next request?
5. **Moderation.** Are comments and discussions pre-moderated (default
   `pending`) or post-moderated (default `approved`)? The app renders both.
6. **Certificates.** What issues one — a module exam, a level final exam, or
   both? `certificate_id` on an attempt result assumes the server decides.

---

## 12. Where this lives in the app

| Layer | File |
|---|---|
| Endpoint paths | `lib/src/services/api/api_contract.dart` |
| Assessment DTOs + defensive parsing | `lib/src/features/assessments/data/models/assessment_models.dart` |
| Assessment repository | `lib/src/features/assessments/data/repositories/api_assessment_repository.dart` |
| Academy DTOs + defensive parsing | `lib/src/services/api/academy_dto.dart` |
| Repository contracts | `lib/src/features/dental/domain/repositories/academy_repositories.dart` |
| Real implementations | `lib/src/features/dental/data/repositories/api_academy_repositories.dart` |
| Mock implementations | `lib/src/features/dental/data/repositories/mock_academy_repositories.dart` |
| Fixtures | `assets/mock_api/*.json` |
| Contract tests | `test/academy_dto_fixture_test.dart`, `test/mock_academy_repositories_test.dart` |
