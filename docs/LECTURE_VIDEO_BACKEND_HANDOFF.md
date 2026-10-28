# Lecture and Video API Handoff

## Contract status

All paths below are proposals based on `ApiContract` and `BACKEND_ENDPOINT_HANDOFF.md`; **none has been verified against a live Laravel service or approved OpenAPI document**. Flutter uses the shared Dio client, a Firebase ID token as `Authorization: Bearer …`, the installation-scoped `X-Device-Id` where available, and a generated `X-Request-Id`. The device identifier is not hardware attestation. Requests are HTTPS-only in production. No example below is a real server response.

The backend must confirm field names/types, status codes, access-policy semantics, ordering, idempotency, and whether progress completion is a distinct event. Flutter must not infer entitlement from assigned level or local UI state.

## Required operations

| # | Purpose and proposed operation | Method / authentication | Request fields | Expected response DTO | Error and expiry behavior | Flutter boundary | Backend status |
|---|---|---|---|---|---|---|---|
| 1 | Course details: `/v1/courses/{course}` | GET; Firebase Bearer, device header if required | Course ID in path | `ApiCourseDto`: `id`, `title`, `level`, `entitlement_status`, optional description/count | 401 session; 403 approval/entitlement/device; 404 hidden/deleted; 5xx retryable. Course expiry/revocation must be explicit or mapped to stable error codes. | `CandidateApiGateway.course`; `CandidateApiCubit.loadCourse`; `level_screens.dart` | PROPOSED_REQUIRED |
| 2 | Curriculum: `/v1/courses/{course}/lectures?page=&per_page=` | GET; Firebase Bearer | Course ID, page/per-page | `ApiPage<ApiLectureDto>` with stable server ordering and optional chapter fields | 401/403/404; 429/5xx; pagination metadata must be valid. | `CandidateApiGateway.lectures`; `CandidateApiCubit.loadLectures`; `level_screens.dart` | PROPOSED_REQUIRED |
| 3 | Lecture metadata: `/v1/courses/{course}/lectures/{lecture}` | GET; Firebase Bearer | Course and lecture IDs | `ApiLectureDto`: ID/title/duration/completed, optional `has_video`, chapter and access status | 403 must not reveal protected metadata; 404 for deleted/unknown; malformed DTO fails closed. | `CandidateApiGateway.lecture`; `CandidateApiCubit.loadLecture`; `lecture_screens.dart` | PROPOSED_REQUIRED |
| 4 | Lecture access check | No separate verified route. Proposed behavior: metadata may return `access_status`; the playback-authorization operation is the **authoritative check** immediately before media use. If a distinct check endpoint is required, Laravel must specify it. | Candidate identity, course/lecture IDs, current device/session | Explicit access status or stable error code; no media URL in a check-only response | 401 expired identity; 403 pending/suspended/device mismatch/locked/revoked; 404 hidden/deleted. Do not retry permanent denials automatically. | Metadata and playback requests above; presentation maps typed failures without treating local course level as access. | CONTRACT_DECISION_REQUIRED |
| 5 | Issue playback authorization: `/v1/courses/{course}/lectures/{lecture}/playback-authorizations` | POST; Firebase Bearer and verified device/session | Course/lecture IDs; request correlation ID; idempotency semantics TBD | `ApiPlaybackDto`: HTTPS URL, `expires_at`, `resume_seconds`, optional media-session ID, capabilities, qualities, subtitles and server completion policy | 401/403/404; 410 or `PLAYBACK_AUTHORIZATION_EXPIRED`; malformed/insecure URL rejected. Recheck approval, course entitlement and device at issue time. | `CandidateApiGateway.authorizePlayback`; `CandidateApiCubit.authorizePlayback`; `lecture_screens.dart` | PROPOSED_REQUIRED |
| 6 | Refresh playback authorization | Proposed repeat POST to the same playback-authorizations route, issuing a new session/URL. No separate refresh route is assumed. | Same IDs and auth/device context; prior session ID may be included only if Laravel confirms the field | New `ApiPlaybackDto` with a new expiry; the previous authorization must not be prolonged client-side | 401/403 stop playback; 410 may trigger one explicit reauthorization attempt; never retry indefinitely or fall back to an unsecured URL. | Same authorization boundary; retry action reissues the request. | PROPOSED_REQUIRED |
| 7 | Read lecture progress: `/v1/courses/{course}/lectures/{lecture}/progress` | GET; Firebase Bearer | Course/lecture IDs | `ApiLectureProgressDto`: `position_seconds`, `completed`, optional `watched_seconds`, `updated_at` | 401/403/404; offline/timeout yields visible unsynced/error state. Server response is authoritative when available. | `CandidateApiGateway.lectureProgress`; `CandidateApiCubit.loadProgress`; `lecture_screens.dart` | PROPOSED_REQUIRED |
| 8 | Submit progress: same `/progress` route | PUT; Firebase Bearer | `position_seconds`, `watched_seconds`, `completed`; request ID; idempotency key/policy TBD | Server-confirmed `ApiLectureProgressDto` | Validate duration bounds; 401/403 stop sync; 409 stale/conflict policy TBD; 429/5xx bounded retry/manual retry. Server decides accepted position. | `CandidateApiGateway.saveLectureProgress`; `CandidateApiCubit.saveProgress`; `LectureProgressCoordinator` | PROPOSED_REQUIRED |
| 9 | Completion event | Current Flutter proposal sends `completed: true` through PUT progress only after end-of-media plus the returned completion policy. If Laravel requires a distinct event, propose `POST /v1/courses/{course}/lectures/{lecture}/completion-events`; this path and DTO are **not implemented or confirmed**. | Candidate/course/lecture; server session; idempotency key if a separate event is adopted | Server-confirmed progress/completion state; no client-calculated score or unlock decision | Laravel validates watched-time/seek policy and is the sole authority for completion and subsequent unlocks. A client seek alone must not complete a lecture. | Progress DTO/write and completion-policy handling in `lecture_screens.dart` | CONTRACT_DECISION_REQUIRED |
| 10 | Previous/next lecture metadata: `/v1/courses/{course}/lectures?page=&per_page=` | GET; Firebase Bearer | Course ID and pagination; stable order is required | Ordered `ApiPage<ApiLectureDto>`; each selected lecture still requires its own access check and authorization | Locked/deleted next item must produce a typed failure on selection; never assume list presence grants playback. | `CandidateApiCubit.loadLectures`; player navigation in `lecture_screens.dart` | PROPOSED_REQUIRED |
| 11 | Course progress: `/v1/courses/{course}/progress` | GET; Firebase Bearer | Course ID | `ApiCourseProgressDto`: completed/total counts, optional last lecture and timestamp | Owner-only; define historical entitlement behavior and consistency with lecture progress. | `CandidateApiGateway.courseProgress`; `CandidateApiCubit.loadCourseProgress`; `level_screens.dart` | PROPOSED_REQUIRED |
| 12 | Course entitlement: `/v1/candidate/entitlements?page=&per_page=` | GET; Firebase Bearer | Pagination | `ApiPage<ApiCourseEntitlementDto>` with per-course status, activation, optional expiry | Owner-only; expired/revoked are not active. Flutter must fetch all required pages before using the list as display data. Playback remains server-authorized. | `CandidateApiGateway.entitlements`; candidate repository | PROPOSED_REQUIRED |
| 13 | Device status: `/v1/candidate/device` | GET; Firebase Bearer plus `X-Device-Id` | Device ID/platform headers | `ApiDeviceDto`: server status, optional registered device/bind time/reset request | 401 session expired; 403 mismatch/revoked/suspended; unavailable status must remain an error, never a local approval. | `CandidateApiGateway.device`; `CandidateApiCubit.loadDevice`; account/device screen | PROPOSED_REQUIRED |
| 14 | Lecture quiz: `/v1/courses/{course}/lectures/{lecture}/quiz` and `/quiz/attempts` | GET quiz, POST attempt; Firebase Bearer | IDs; answers map keyed by question/option IDs; pagination for attempt history | `ApiPage<ApiQuizQuestionDto>` without answer key; `ApiQuizResultDto` returned by server | Locked/unavailable/403/404 and attempt-limit/409/429 states must be explicit. Server grades and decides pass status. | `CandidateApiGateway.quizQuestions/submitQuiz`; quiz screens and `CandidateApiCubit` | PROPOSED_REQUIRED |
| 15 | Lecture discussions: `/v1/courses/{course}/lectures/{lecture}/questions` | GET list, POST question/reply; Firebase Bearer | IDs, page; POST `body`, optional `parent_id` | `ApiPage<ApiDiscussionPostDto>` / server-created post with moderation status | 401/403/404/422/429; verify parent belongs to the same lecture; deleted or unauthorized discussion must not be silently recreated. | `CandidateApiGateway.lectureAsk/postAsk`; community screens and `CandidateApiCubit` | PROPOSED_REQUIRED |

### Wire examples (fixtures only)

```json
{"data":{"id":"course-a","title":"Foundations","level":1,"entitlement_status":"active","description":"Fixture only","lectures_count":12}}
```

```json
{"data":[{"id":"lecture-a","title":"Oral anatomy","duration_seconds":1200,"completed":false,"chapter_id":"chapter-1","chapter_title":"Foundations","has_video":true,"access_status":"available"}],"meta":{"current_page":1,"last_page":1,"per_page":50,"total":1}}
```

```json
{"data":{"url":"https://media.example.invalid/short-lived/manifest.m3u8","expires_at":"2030-01-01T10:05:00Z","resume_seconds":240,"session_id":"fixture-session","capabilities":{"adaptive_quality":true,"manual_quality_selection":false,"subtitles":false,"audio_track_selection":false},"quality_options":[],"subtitle_tracks":[],"completion_policy":{"minimum_watched_ratio":0.9,"allow_seeking":true}}}
```

```json
{"data":{"position_seconds":240,"watched_seconds":200,"completed":false,"updated_at":"2030-01-01T10:00:00Z"}}
```

Progress PUT fixture:

```json
{"position_seconds":255,"watched_seconds":215,"completed":false}
```

Course progress and entitlement fixtures:

```json
{"data":{"completed_lectures":3,"total_lectures":12,"last_lecture_id":"lecture-a","updated_at":"2030-01-01T10:00:00Z"}}
{"data":[{"course_id":"course-a","status":"active","activated_at":"2030-01-01T09:00:00Z","expires_at":null}],"meta":{"current_page":1,"last_page":1,"per_page":20,"total":1}}
```

Device, quiz and discussion fixtures:

```json
{"data":{"status":"current","registered_device":{"name":"Fixture phone"},"bound_at":"2030-01-01T09:00:00Z","reset_request":null}}
{"data":[{"id":"question-a","prompt":"Fixture question","options":[{"id":"option-a","label":"Option A"}]}],"meta":{"current_page":1,"last_page":1,"per_page":20,"total":1}}
{"data":{"attempt_id":"attempt-a","score":1,"total":1,"passed":true}}
{"data":[{"id":"post-a","body":"Fixture question","parent_id":null,"moderation_status":"pending"}],"meta":{"current_page":1,"last_page":1,"per_page":20,"total":1}}
```

All `.invalid` media hosts and fixture identities above are deliberately non-production examples. No test fixture may be wired into release mode as course content.

## Security and policy requirements for Laravel/CDN

Recommended flow: Flutter sends Firebase ID token and device/session context → Laravel verifies Firebase identity, candidate approval, individual course entitlement and device/session policy → Laravel issues short-lived playback authorization → authorized HLS delivery serves the manifest **and every segment/key** under equivalent authorization → Flutter reports progress → Laravel validates and confirms progress/completion.

- Use short-lived, revocable playback sessions. Refresh must recheck all access conditions and must not extend an old URL in Flutter.
- Protect HLS segments, alternate renditions, captions, and encryption keys consistently. A signed manifest URL alone does not prevent redistribution of its contents.
- Use a CDN/media provider with authorization at segment/key delivery. Consider DRM only after selecting a real provider, license service, platform support matrix, and end-to-end integration; Flutter does not currently implement DRM.
- Never rely on client-side level, course, device, watched-time, or completion checks as authorization.
- Avoid logging raw playback URLs, query signatures, tokens, captions, or request bodies. Keep correlation IDs non-secret.
- Confirm whether media requires request headers/cookies or signed URLs; current `video_player` integration uses the HTTPS URL and does not invent media headers.
- Define idempotency, monotonic/stale progress reconciliation, server watched-time validation, seek rules, completion threshold, completion endpoint choice, and next-lecture unlock policy.

## Flutter locations and verification boundary

`ApiContract`/`CandidateApiGateway` define proposed route construction; `api_dto.dart` validates response DTOs; `BackendApiClient` supplies request IDs, cancellation and typed failures; `CandidateApiCubit` holds request state; `lecture_progress_coordinator.dart` coalesces and serializes progress; `lecture_screens.dart` owns presentation/controller lifecycle; `level_screens.dart` presents course/curriculum and aggregate progress. These boundaries have automated Flutter tests with deterministic HTTP adapters. They do **not** prove Laravel compatibility, HLS/CDN delivery, device enforcement, or physical-device protection.
