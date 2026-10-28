# Master Key Academy candidate API contract — proposed

**Status (2026-10-27):** The repository contains a Flutter client and Firebase configuration, but no candidate backend implementation or verified candidate API endpoint. Every `/v1/...` path below is **PROPOSED_REQUIRED**, not an existing server route. `ApiContract` and `CandidateApiGateway` express these proposals in Dart. Backend and Flutter teams must agree on an OpenAPI contract and test environment before enabling real-mode calls.

## VERIFIED_EXISTING — client behavior only

- `AuthRepositoryImpl` in `StateWrapper` defaults to `FirebaseAuthDataSource`. Sign up, sign in, sign out, password recovery/change, verification-email send/action-code application/reload and session restoration use the Firebase Auth SDK. Session verification reflects `FirebaseUser.emailVerified`; a six-digit OTP is not claimed. This verifies the *code path*, not a successful live Firebase round trip in this task.
- `AppConfig.dio` is the shared Dio client. `AuthTokenInterceptor` obtains a Firebase ID token from the current Firebase user and sends `Authorization: Bearer <ID token>`, `X-Device-Id`, and `X-Device-Platform`. The device ID is an install identifier, not a trusted authorization factor.
- `SessionBloc` restores local Firebase auth state and handles API 401 expiry; logout calls the active Firebase repository. The older custom bearer-token `AuthService` and `/auth/*` paths remain in the tree but are **not** selected by the active DI path. Do not create a second login flow.
- No live Laravel endpoint, protected video, push delivery, document upload service, or backend test credentials have been verified.

## PROPOSED_REQUIRED endpoint inventory

All candidate endpoints, except app version, require a valid Firebase ID token verified server-side. Protected endpoints additionally require approved verification, an **active entitlement for the requested course**, and valid device/session binding. `GET` catalog visibility can be allowed before approval, but protected lecture details and media cannot. Paths with `{course}` and `{lecture}` must be resolved against server-owned relationships; never trust a client-supplied level.

| Method | Path | Request | Expected response data | Required policy |
|---|---|---|---|---|
| DELETE | `/v1/candidate/sessions/current` | Current Firebase token + device headers | `204` or `{status}` | Revoke server session/device grant; Firebase sign-out remains client-owned |
| GET | `/v1/candidate/profile` | — | `{id, firebase_uid, name, email, phone?, education?}` | Owner only; bootstrap/current user |
| PATCH | `/v1/candidate/profile` | `{name, phone?, education?}` | Updated profile object | Owner; 422 field errors |
| GET | `/v1/candidate/verification` | — | `{status, assigned_level?, document_name?, rejection_reason?, reviewed_at?}` | Owner; reviewer/admin controls status and level |
| POST | `/v1/candidate/verification/document` | Multipart `document` | Verification object, normally `pending` | Owner; type/size validation; never approve on upload |
| PUT | `/v1/candidate/verification/document` | Multipart `document` | Verification object, normally `pending` | Owner; replacement/resubmission policy |
| GET | `/v1/levels` | `page`, `per_page` | Paginated `{id, name, summary}` | Authenticated classification catalog |
| GET | `/v1/levels/{level}` | `level` | Level summary | Authenticated; level is not an entitlement |
| GET | `/v1/courses` | `level?`, `q?`, `page`, `per_page` | Paginated course summaries with `entitlement_status` | Catalog visibility policy TBD |
| GET | `/v1/candidate/courses` | `page`, `per_page` | Paginated candidate course summaries | Owner; active/expired/revoked status visible |
| GET | `/v1/candidate/entitlements` | `page`, `per_page` | Paginated `{course_id, status, activated_at, expires_at?}` | Owner; admin-managed records |
| GET | `/v1/courses/{course}` | Course ID | `{id, level, title, description, entitlement_status, lectures_count}` | Authenticated; protected fields only with entitlement |
| GET | `/v1/courses/{course}/progress` | Course ID | `{completed_lectures, total_lectures, last_lecture_id?, updated_at}` | Owner + active or historical entitlement per policy |
| GET | `/v1/courses/{course}/lectures` | Course ID, `page`, `per_page` | Paginated lecture summaries | Approved + active course entitlement |
| GET | `/v1/courses/{course}/lectures/{lecture}` | IDs | `{id, course_id, title, duration_seconds, completed, resources[]}` | Approved + active course entitlement |
| POST | `/v1/courses/{course}/lectures/{lecture}/playback-authorizations` | IDs, verified device/session | `{url, expires_at, resume_seconds, quality_options?}` | Recheck entitlement, approval and device at issue time; short TTL |
| GET | `/v1/courses/{course}/lectures/{lecture}/progress` | IDs | `{position_seconds, completed, updated_at}` | Owner + active course entitlement |
| PUT | `/v1/courses/{course}/lectures/{lecture}/progress` | `{position_seconds, completed}` | Updated progress | Owner + active course entitlement; validate position bounds |
| GET | `/v1/courses/{course}/lectures/{lecture}/quiz` | IDs | Quiz metadata + question IDs/prompts/options; **no correct answers** | Approved + active course entitlement |
| POST | `/v1/courses/{course}/lectures/{lecture}/quiz/attempts` | `{answers: {question_id: option_id}}` | `{attempt_id, score, total, passed, submitted_at}` | Server scores, enforces attempt policy and idempotency |
| GET | `/v1/courses/{course}/lectures/{lecture}/quiz/attempts` | IDs, `page` | Paginated candidate attempts | Owner + course access/history policy |
| GET | `/v1/courses/{course}/lectures/{lecture}/quiz/attempts/{attempt}` | Attempt ID | Score plus permitted answer review | Owner; release answers only per assessment policy |
| GET | `/v1/courses/{course}/lectures/{lecture}/questions` | IDs, `page` | Paginated lecture Ask threads/replies | Approved + active course entitlement |
| POST | `/v1/courses/{course}/lectures/{lecture}/questions` | `{body, parent_id?}` | `{id, body, parent_id?, moderation_status}` | Approved + active course entitlement; rate-limit/moderate |
| POST | `/v1/courses/{course}/lectures/{lecture}/questions/{post}/reports` | `{reason}` | `{report_id, status}` | Entitled candidate; server verifies post belongs to lecture |
| GET | `/v1/courses/{course}/conversation` | Course ID, `page` | Paginated course-wide posts/replies | Approved + active course entitlement |
| POST | `/v1/courses/{course}/conversation` | `{body, parent_id?}` | `{id, body, parent_id?, moderation_status}` | Approved + active course entitlement; rate-limit/moderate |
| POST | `/v1/courses/{course}/conversation/{post}/reports` | `{reason}` | `{report_id, status}` | Entitled candidate; post belongs to course |
| GET | `/v1/courses/{course}/announcements` | Course ID, `page` | Paginated `{id, title, body, published_at}` | Define per-course audience and historical access |
| GET | `/v1/courses/{course}/announcements/{id}` | Announcement ID | Announcement detail | Same course audience check |
| GET | `/v1/candidate/announcements` | `page` | Paginated cross-course/public announcement feed | Authenticated; filter by candidate course entitlement and public audience |
| GET | `/v1/candidate/announcements/{id}` | Announcement ID | Announcement detail and target course | Same audience check; no cross-course leak |
| GET | `/v1/candidate/notifications` | `page`, `per_page`, `unread?` | Paginated `{id, title, body, type, read_at?, target?}` | Owner only |
| GET | `/v1/candidate/notifications/{id}` | Notification ID | Notification detail | Owner only; validate target deep link |
| PATCH | `/v1/candidate/notifications/{id}` | `{read: true}` | `{id, read_at}` or `204` | Owner only |
| GET | `/v1/candidate/notification-preferences` | — | `{email, push, categories...}` | Owner only |
| PUT | `/v1/candidate/notification-preferences` | Preference booleans | Saved preferences | Owner; honor consent |
| POST | `/v1/candidate/push-tokens` | `{token, platform}` | `204` or registration ID | Owner + current device; rotate/delete on logout |
| GET | `/v1/candidate/settings` | — | Account settings object | Owner only |
| PATCH | `/v1/candidate/settings` | Allowed settings fields | Updated settings | Owner; 422 validation |
| GET | `/v1/candidate/device` | Device header | `{status, registered_device, bound_at, reset_request?}` | Owner; server-owned binding |
| POST | `/v1/candidate/device-reset-requests` | `{reason}` | `{request_id, status: pending}` | Owner; **does not** reset binding locally |
| POST | `/v1/candidate/support-requests` | `{subject, message, category?}` | `{ticket_id, status, created_at}` | Owner; abuse protection |
| DELETE | `/v1/candidate/account` | Explicit confirmation + recent-auth proof | `202 {request_id,status}` or `204` | Owner; deletion/retention policy, then revoke sessions |
| GET | `/v1/app/version` | `platform`, installed version/build | `{min_version, latest_version, mandatory, store_url}` | Public; signed/controlled policy recommended |

## Shared wire format and validation

- Success single resource: `{ "data": { ... } }`; list: `{ "data": [ ... ], "meta": { "current_page": 1, "last_page": 1, "per_page": 20, "total": 0 } }`. `ApiPage` accepts `currentPage`/`lastPage` aliases, but the backend should choose one stable format. IDs are strings; timestamps are ISO 8601 UTC. A `204` has no body.
- Error: `{ "code": "COURSE_ACCESS_DENIED", "message": "...", "errors": { "field": ["..."] }, "request_id": "..." }`. Required HTTP cases: 400 malformed, 401 invalid/expired identity, 403 approval/entitlement/device denial, 404 unknown or concealed resource, 409 state conflict (e.g. duplicate attempt), 413 upload too large, 415 unsupported media type, 422 field validation, 429 throttling, 5xx service failure. Backend should provide stable machine codes without exposing sensitive details.
- Pagination uses positive `page` and bounded `per_page`. Entitlements must be fetched across **all** pages before candidate access is considered complete; a missing/truncated page fails closed. Sorting must be deterministic. Client does not infer other courses from assigned level.
- Multipart upload uses field `document`, accepted PDF/JPEG/PNG policy to be confirmed, client filename, progress callback and cancellation. Backend must validate actual content/MIME/size, scan/store privately, return reviewer-owned state and never trust extension alone. Cancellation does not guarantee the server rolled back a completed upload; response/status refresh is authoritative.
- Playback URL must be HTTPS, short-lived, scoped to candidate/course/lecture/device and reissued on expiry. Do not return permanent S3 object URLs. A playback authorization is separate from a lecture listing and must repeat server entitlement validation. Flutter currently has no real HLS/DRM integration.
- Quiz questions must omit correct answers before submission. Server owns question set, scoring, passing rule, retries and attempt history. Client demo scoring is not an accepted production result.
- Discussion/notification targets must be checked against course and lecture membership. Device binding cannot be reset by the candidate endpoint; only an administrative workflow can approve reset.
- Account deletion needs verified reauthentication/confirmation, retention rules and Firebase user deletion coordination. Local UI preparation is not deletion.

## Firebase/Laravel compatibility

If Laravel is the candidate API, middleware must verify the Firebase ID token with Firebase Admin SDK (issuer, audience/project, signature, expiry and revoked-user policy), then map `uid` to exactly one candidate. It must never accept the client-supplied candidate ID or level as authorization. Server-side course entitlements, verification, quiz scoring, media authorization and device binding remain authoritative. Firebase Authentication stays the only active mobile login provider. A custom Laravel bearer-token migration would require a separately approved session transition; dormant `/auth/*` code is not evidence that this migration has happened.

## BLOCKED_PENDING_BACKEND

All 45 proposed method/path contracts above await backend implementation, schema approval and environment credentials. No candidate endpoint was called successfully in this task. Required handoff: OpenAPI document, staging base URL, Firebase project identity, test candidate fixtures covering pending/rejected/approved/expired/revoked/device-mismatch states, upload limits, media authorization TTL, quiz policy, notification target types, and deletion/retention policy. See `BACKEND_HANDOFF_CHECKLIST.md`.
