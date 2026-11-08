# Master Key Academy — API contract for the backend team

> This is what the Flutter app already calls. It was derived from the client
> code, not written as a wish list: every path, field name, type and nullability
> below is read by `lib/src/services/api/api_dto.dart`, which validates
> responses strictly. A missing required field, a wrong JSON type, or an unknown
> enum value becomes a `ServerFailure` and the screen shows an error instead of
> content.
>
> **المصدر:** الكلام هنا مستخرج من كود التطبيق نفسه. التطبيق بيتحقق من كل حقل،
> فأي حقل ناقص أو نوعه غلط (مثلاً `id` رقم بدل نص) = الشاشة بتطلع error مش بتعرض
> المحتوى. الملف ده هو العقد المُلزِم بين الفلاتر والباك إند.

- Machine-readable spec: [`openapi.yaml`](openapi.yaml) — 40 paths, 49 operations
- Laravel route skeleton: [`laravel-routes.php`](laravel-routes.php)
- Canonical sample responses: [`examples/`](examples/)
- Base URL in use: `https://clinic.rcvryclub.tech/api` (`.env` → `API_BASE_URL`)

---

## 1. Where things stand

| | Endpoints | State |
|---|---|---|
| Auth | 4 | Implemented and verified live on 2026-11-04 |
| Everything else | 45 | Not implemented — currently 404 in real mode |

The app is wired for all 49; it fails closed where the backend is missing.

### Two blockers outside the API code

1. **TLS certificate does not cover `clinic.rcvryclub.tech`.** The presented
   certificate's SAN lists only `rcvryclub.tech` and `www.rcvryclub.tech`, so
   Dio/Android/iOS reject the connection (`CERTIFICATE_VERIFY_FAILED`); only
   `curl -k` gets through. Either reissue the certificate including
   `clinic.rcvryclub.tech` or move the API to a covered hostname. We will not
   add a certificate-bypass callback to the app.
2. **`/v1/me` and `/v1/auth/logout` return 403 until the initial password is
   replaced.** The app handles this (it routes to the initial-password screen),
   but it means session restore is unavailable before the first password change.
   Confirm that is intended.

---

## 2. Conventions

### Response envelopes

Single resource — the `data` wrapper is preferred (a bare object is also parsed):

```json
{ "data": { "id": "foundations", "title": "Dental Foundations" } }
```

Paginated collection:

```json
{ "data": [ ... ],
  "meta": { "current_page": 1, "last_page": 3, "per_page": 20, "total": 54 } }
```

`meta.current_page`, `meta.last_page` and `meta.total` are **required on every
paginated response**. The client enforces `current_page >= 1`,
`last_page >= current_page`, `total >= 0`, and rejects the page otherwise — an
empty result must still report `current_page: 1, last_page: 1, total: 0`.

> Use `->paginate()`. `simplePaginate()` and `cursorPaginate()` omit
> `last_page`/`total`, which the client reads as `0` and then rejects.

### Error envelope

```json
{ "message": "Human readable reason.",
  "error":   { "code": "MACHINE_CODE" },
  "errors":  { "field": ["validation detail"] },
  "request_id": "..." }
```

`message` is shown to the candidate (first entry of `errors` is used as a
fallback), so keep it user-safe and under 300 characters. Laravel's default 422
body already fits.

| Status | Meaning in the app |
|---|---|
| `401` | **Clears the stored token and signs the candidate out.** Use only for a bad/expired token |
| `403` | Authenticated but not permitted — session survives. Use this for "no entitlement", "wrong device", "level not reached" |
| `404` | Not found |
| `409` | Conflict (e.g. a reset request is already open) |
| `410` | Playback authorization expired → the app silently re-authorizes |
| `413` / `415` | Upload too large / wrong type — both have dedicated messages |
| `422` | Validation — shown inline on forms |
| `429` | Throttled |
| `5xx` | Generic server message + retry button |

> ⚠️ Returning `401` where you mean `403` logs the candidate out mid-session.
> This is the single easiest way to break the app.

| Machine code | Effect |
|---|---|
| `PASSWORD_CHANGE_REQUIRED` (with 403) | Routes to the initial-password screen |
| `PLAYBACK_AUTHORIZATION_EXPIRED` (or HTTP 410) | Re-requests a playback authorization |

### Headers on every request

| Header | Value |
|---|---|
| `Authorization` | `Bearer <sanctum token>` (absent only before login) |
| `X-Device-Id` | 64 lowercase hex chars — stable per installation; **bind it to the account for single-device enforcement** |
| `X-Device-Platform` | `android`, `iOS`, `web`, `macOS`, `windows`, `linux`, `fuchsia` — Dart's `TargetPlatform.name`, note the exact casing of `iOS`/`macOS` |
| `X-Installation-Secret` | 64 lowercase hex chars, installation-scoped secret |
| `X-Request-Id` | opaque per-request id — please echo it as the `x-request-id` response header for tracing |

The client attaches credentials only when scheme + host + port match
`API_BASE_URL` exactly, so the API must stay on one origin (a redirect to
another host silently drops the token).

### Types that bite

| Rule | Why |
|---|---|
| **Every `id` is a JSON string** | `"id": 7` fails. Cast in resources: `'id' => (string) $this->id` |
| `level`, `duration_seconds`, `lectures_count`, `assigned_level` are **integers** | `"1"` as a string fails |
| Booleans are real booleans | `0`/`1`/`"true"` fail |
| Timestamps are ISO-8601 parseable by `DateTime.parse` | Laravel's default JSON format is fine; an unparseable non-null value is a hard failure |
| Path ids must match `^[A-Za-z0-9][A-Za-z0-9._~-]{0,127}$` | The client refuses to even send a request for an id outside this set |

---

## 3. Endpoints

Priority: **P0** = called by a live screen, app is broken without it ·
**P1** = screen exists, wiring pending · **P2** = contract only.

### 3.1 Auth — done

| | Endpoint | Notes |
|---|---|---|
| ✅ | `POST /v1/auth/login` | Returns `data.token`, `data.token_type`, `data.password_change_required`, `data.user` |
| ✅ | `POST /v1/auth/logout` | The app clears local state even if this fails |
| ✅ | `POST /v1/auth/initial-password` | Body `{current_password, password, password_confirmation}` |
| ✅ | `GET /v1/me` | `password_changed_at == null` → initial-password screen |

Not implemented, and the app explicitly reports "not available on this backend"
rather than calling them: sign-up, forgot password, reset password, email
verification, profile update via auth. Tell us if any of those are coming.

On `/v1/me`: there is no email-verification flag today, so the app skips email
verification entirely. **If you add `email_verified_at`, `null` will start
meaning "unverified" and will block verified-only screens — coordinate with us
before adding it.**

### 3.2 Candidate

| Pri | Endpoint | Notes |
|---|---|---|
| **P0** | `GET /v1/candidate/profile` | `is_newly_registered` and `profile_complete` are **required booleans**; the app fails hard without them |
| **P0** | `PATCH /v1/candidate/profile` | Body `{name, phone, education}`; the app refetches profile + entitlements after |
| **P0** | `GET /v1/candidate/entitlements` | Access control lives here. Paged with `per_page=100`, and `meta.current_page` must equal the requested page |
| P1 | `GET /v1/candidate/verification` | |
| P1 | `POST /v1/candidate/verification/document` | `multipart/form-data`, file part named `document`, streamed with progress |
| P1 | `PUT /v1/candidate/verification/document` | Replacement after a rejection |
| P1 | `GET /v1/candidate/device` | Single-device state |
| P1 | `POST /v1/candidate/device-reset-requests` | Body `{reason}` → `{request_id, status}` |
| P1 | `POST /v1/candidate/support-requests` | Body `{subject, message}` → `{ticket_id, status}` |
| P2 | `GET` / `PATCH /v1/candidate/settings` | Read as a free-form object today |
| P2 | `DELETE /v1/candidate/sessions/current` | Server-side session teardown |
| P2 | `DELETE /v1/candidate/account` | **JSON body on DELETE** — `{confirmation}` |

`profile` → `{name, email, phone, education, is_newly_registered,
profile_complete, assigned_level}`. The app derives the verification gate as
`!is_newly_registered && profile_complete ? approved : profile_incomplete`.
Send `""` (not `null`) for an unset `phone`/`education`.

`verification.status` is a **closed set** — any other value blanks the screen
with `Unknown verification status.`:

```
profile_incomplete · not_submitted · uploading · pending · approved · rejected · blocked
```

(`uploading` is a client-side transient; the server normally returns one of the
other six.)

`entitlement.status` is a closed set too — `active`, `expired`, `revoked`,
`suspended`. And `expires_at`, when non-null, **must be strictly after
`activated_at`**, otherwise the entire entitlement page is rejected. Use `null`
for open-ended access.

`device.status`: `current`/`registered` (this device holds the binding) ·
`mismatch` (another device does) · `reset_required`/`revoked`/`device_revoked`
(binding cleared, admin action needed) · `locked`/`suspended` (account block).

Both receipt endpoints are strict: `request_id` + `status`, and
`ticket_id` + `status`, all non-empty strings, or the app rejects the receipt.

### 3.3 Catalog

| Pri | Endpoint | Notes |
|---|---|---|
| **P0** | `GET /v1/courses` | `?page&per_page=20&level` |
| **P0** | `GET /v1/candidate/courses` | Enrolled courses, same item shape |
| **P0** | `GET /v1/courses/{id}` | |
| **P0** | `GET /v1/courses/{id}/lectures` | `?page&per_page=50` |
| **P0** | `GET /v1/courses/{id}/lectures/{lid}` | |
| **P0** | `GET /v1/courses/{id}/progress` | `total_lectures >= completed_lectures` is enforced |
| P1 | `GET /v1/levels` | Free-form objects today |
| P2 | `GET /v1/levels/{id}` | Not called by any screen yet |

`course` → `{id, title, level, entitlement_status, description?,
lectures_count?}`. **`entitlement_status` is required on every course, including
in the public catalog** — it is this candidate's relationship to the course
(`active`/`expired`/`revoked`/`suspended`, plus `none` when there is no grant).

`lecture` → `{id, title, duration_seconds, completed, chapter_id?,
chapter_title?, has_video?, has_quiz?, access_status?}`. `completed` is
**required** and is per-candidate. `chapter_id`/`chapter_title` group lectures
into sections in the UI; `has_quiz` controls whether the quiz tab appears.

### 3.4 Playback — the security boundary

| Pri | Endpoint | Notes |
|---|---|---|
| **P0** | `POST /v1/courses/{id}/lectures/{lid}/playback-authorizations` | POST, not GET — mints a short-lived authorization |
| **P0** | `GET /v1/courses/{id}/lectures/{lid}/progress` | |
| **P0** | `PUT /v1/courses/{id}/lectures/{lid}/progress` | `{position_seconds, watched_seconds, completed}` |

This is the one place to enforce access: check the entitlement, the bound
`X-Device-Id` and the level here, and keep `expires_at` in minutes.

`provider` selects the player, and two shapes are accepted:

```json
{ "provider": "youtube",       "video_id": "dQw4w9WgXcQ",  "expires_at": "...", "resume_seconds": 184 }
{ "provider": "protected_hls", "playback_url": "https://...m3u8", "expires_at": "...", "resume_seconds": 0 }
```

or nested: `"provider": { "type": "youtube", "video_id": "..." }`.

Hard rules — each one is a rejected response if broken:

- `video_id` must match `^[A-Za-z0-9_-]{11}$` (exactly 11 characters)
- every URL must be `https` with a non-empty host
- `"provider": "mock"` is rejected outright
- `expires_at` required and parseable; `resume_seconds` required integer >= 0
  (`resume_position_seconds` is also accepted)
- omitting `provider` falls back to a legacy top-level `url` treated as
  protected HLS — **deprecated, don't use it in new work**

Optional extras, all validated when present: `capabilities` (four booleans),
`quality_options` (`id`, `label`, `height > 0`, `bitrate_kbps > 0`),
`subtitle_tracks` (`id`, `label`, `language`, https `url`), and
`completion_policy` (`minimum_watched_ratio` in `(0, 1]`, `allow_seeking`) —
which is how the server, not the app, owns the completion rule.

When an authorization has expired, answer `410` or
`error.code = PLAYBACK_AUTHORIZATION_EXPIRED` and the app re-authorizes silently.

Progress `PUT` is an idempotent upsert called periodically during playback and
once on exit; return the stored row. Prefer clamping odd values over a 422 — a
validation error here surfaces over the player.

### 3.5 Quiz

| Pri | Endpoint | Notes |
|---|---|---|
| **P0** | `GET /v1/courses/{id}/lectures/{lid}/quiz` | Paginated questions |
| **P0** | `POST /v1/courses/{id}/lectures/{lid}/quiz/attempts` | `{answers: {question_id: option_id}}` |
| P1 | `GET /v1/courses/{id}/lectures/{lid}/quiz/attempts` | Previous attempts |
| P2 | `GET /v1/courses/{id}/lectures/{lid}/quiz/attempts/{aid}` | Review; free-form today |

> ⚠️ **Every option must carry a stable `id`.** The quiz screen builds its
> answer map as `{question.id: option.id}` and dereferences `option.id` without
> a null check, so an option without an id breaks submission.

Never include correctness in `GET .../quiz` — the attempt-review endpoint is the
only one allowed to reveal correct answers. Grading and the pass mark are
server-owned: the app just renders `score`, `total`, `passed`, all four fields
required with exactly those types.

### 3.6 Discussion

| Pri | Endpoint | Notes |
|---|---|---|
| **P0** | `GET` / `POST /v1/courses/{id}/lectures/{lid}/questions` | Threaded via `parent_id` |
| **P0** | `GET` / `POST /v1/courses/{id}/conversation` | Course-wide, same item shape |
| P1 | `POST .../questions/{postId}/reports` | `{reason}`; the app only checks for 2xx |
| P2 | `POST .../conversation/{postId}/reports` | `{reason}` |

`moderation_status` is required: `pending` · `approved` · `rejected` — the UI
renders a distinct state for each. Return the candidate's **own** `pending`
posts so they can see their submission awaiting moderation, but never other
candidates' pending posts.

### 3.7 Announcements & notifications

| Pri | Endpoint | Notes |
|---|---|---|
| **P0** | `GET /v1/candidate/notifications` | |
| **P0** | `PATCH /v1/candidate/notifications/{id}` | Body `{read: true}`; set `read_at` server-side |
| **P0** | `GET` / `PUT /v1/candidate/notification-preferences` | |
| P1 | `GET /v1/candidate/notifications/{id}` | |
| P1 | `GET /v1/candidate/announcements` | Cross-course feed |
| P1 | `GET /v1/candidate/announcements/{id}` | |
| P1 | `GET /v1/courses/{id}/announcements` | |
| P1 | `GET /v1/courses/{id}/announcements/{aid}` | |
| P2 | `POST /v1/candidate/push-tokens` | `{token, platform}`; idempotent upsert |

Read state is carried by **`read_at`, not a boolean** — the client computes
`read = read_at != null`. Send `null` or omit it for unread.

Notification preferences are exactly five required booleans:

```json
{ "verification": true, "lectures": true, "quizzes": true,
  "discussions": true, "announcements": true }
```

If any key is missing or not a boolean, the whole screen fails and the toggles
stay locked. The `PUT` receives the complete set (the app updates optimistically
and reverts on failure), so echo the stored values back. Keep
`notification.category` aligned with these five keys so a disabled category is
never delivered.

### 3.8 App

| Pri | Endpoint | Notes |
|---|---|---|
| P2 | `GET /v1/app/version?platform=` | Free-form today; backs the force-update screen. Proposed: `{latest_version, minimum_version, update_required, store_url, release_notes}` |

---

## 4. Suggested build order

1. **P0 Candidate + Catalog** — `profile`, `entitlements`, `courses`,
   `candidate/courses`, `courses/{id}`, `lectures`, `lecture`,
   `courses/{id}/progress`. This alone makes the app usable end to end.
2. **P0 Playback** — `playback-authorizations` + lecture `progress` (GET/PUT).
   Nothing is watchable before this.
3. **P0 Quiz** — `quiz` + `quiz/attempts` (POST).
4. **P0 Notifications** — inbox, mark-read, preferences.
5. **P0 Discussion** — lecture questions + course conversation.
6. **P1** — verification + document upload, device, support, announcements.
7. **P2** — settings, levels/{id}, push tokens, account deletion, app version,
   attempt review.

Fix the TLS certificate before step 1; nothing can be tested from a real device
until then.

---

## 5. Ten mistakes that will break the app

1. Numeric ids (`"id": 7`) instead of strings.
2. `simplePaginate()` / `cursorPaginate()`, or any paginated response without
   `meta.current_page` + `last_page` + `total`.
3. `401` where `403` was meant — the candidate gets signed out mid-session.
4. Omitting `is_newly_registered` or `profile_complete` from the profile.
5. Omitting `entitlement_status` from a course, or `completed` from a lecture.
6. An entitlement whose `expires_at` is at or before `activated_at`.
7. Quiz options without an `id`.
8. A verification, entitlement, moderation or device status outside its closed
   set.
9. Notification read state as a boolean instead of `read_at`.
10. A non-https playback URL, or a `video_id` that is not exactly 11 characters.

Anything ambiguous here, ping the Flutter side before implementing — it is much
cheaper than a shape mismatch found on a device.
