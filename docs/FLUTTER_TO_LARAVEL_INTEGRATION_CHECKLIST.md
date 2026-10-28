# Flutter-to-Laravel Integration Checklist

All `/v1` routes below are proposed contracts, not verified live services. Confirm OpenAPI, response DTOs, stable error codes, pagination, idempotency, and per-resource authorization before setting real mode against staging. Never use production endpoints for development tests.

| Backend capability | Proposed operation | Flutter integration boundary | DTO/state boundary | Flutter verification needed |
|---|---|---|---|---|
| Firebase identity verification and candidate mapping | Verify Firebase ID token on every protected request; map UID to one candidate | `lib/src/services/api/backend_api_client.dart`; shared token provider/interceptor | `lib/src/services/api/api_dto.dart`; `Failure` mapping | Expired/revoked token, wrong audience, unmapped UID, 401 and safe sign-out. |
| Candidate profile | `GET/PATCH /v1/candidate/profile` | `CandidateApiGateway`; `CandidateBackendRepository`; `CandidateCubit` | Candidate/profile DTOs in `api_dto.dart` | 200, 422 field errors, offline/retry, account isolation. |
| Verification state and document upload/replacement | `GET /v1/candidate/verification`; `POST/PUT /v1/candidate/verification/document` | `CandidateApiGateway`; `CandidateCubit`; candidate document screens | Verification DTO and multipart boundary | 413/415/422, cancellation, app resume, pending/rejected/approved server states. Upload never implies approval. |
| Levels/catalog | `GET /v1/levels`, `/v1/levels/{level}`, `/v1/courses` | `CandidateApiGateway`; `CandidateApiCubit`; `level_screens.dart` | `ApiCourseDto` / paged API DTO | Empty catalog, query/pagination, invalid DTO, no mock fallback in real mode. |
| Candidate courses and individual entitlements | `GET /v1/candidate/courses`, `/v1/candidate/entitlements` | Candidate backend repository and `CandidateApiGateway` | Course-entitlement DTO/page | Fetch required pages; active vs expired/revoked/suspended; fail closed on partial data. Level is not entitlement. |
| Course detail, curriculum, and lecture detail | `GET /v1/courses/{course}`, `/lectures`, `/lectures/{lecture}` | `CandidateApiGateway`; `CandidateApiCubit`; `level_screens.dart`, `lecture_screens.dart` | `ApiCourseDto`, `ApiLectureDto`, page metadata | Loading/empty/retry/401/403/404 and direct URL access denial. |
| Course aggregate progress | `GET /v1/courses/{course}/progress` | `CandidateApiGateway`; `CandidateApiCubit`; learning/history screens | Course progress DTO | Empty course, historical entitlement policy, server-authoritative totals. |
| Playback authorization, renewal, and protected media | `POST /v1/courses/{course}/lectures/{lecture}/playback-authorizations` | `CandidateApiGateway`; `CandidateApiCubit`; `lecture_screens.dart` | `ApiPlaybackDto` | HTTPS URL/TTL validation, expired authorization, one controlled renewal, 401/403/network states; server protects manifest and segments. |
| Durable lecture progress and completion | `GET/PUT .../lectures/{lecture}/progress` | `CandidateApiGateway`; `LectureProgressCoordinator`; `SecureLectureProgressStore`; player in `lecture_screens.dart` | Progress DTO and `LectureProgressSample` | Restart recovery, reconnection, user/lecture isolation, reconciliation, duplicate-safe PUT, server acknowledgement, no local completion approval. |
| Quiz delivery, attempt, and review | `GET .../quiz`; `POST .../quiz/attempts`; `GET .../quiz/attempts[/{attempt}]` | `CandidateApiGateway`; `CandidateApiCubit`; quiz/result screens | `ApiQuizQuestionDto`, `ApiQuizResultDto`, paged attempts | Questions contain no answer key; server scoring, attempt limits, review policy, duplicate submission handling. |
| Lecture Ask and reports | `GET/POST .../lectures/{lecture}/questions`; `POST .../questions/{post}/reports` | `CandidateApiGateway`; `CandidateApiCubit`; Ask screens | `ApiDiscussionPostDto` | Pending moderation, parent scope, pagination, 403/404/422/429, no false local-success state. |
| Course conversation and reports | `GET/POST /v1/courses/{course}/conversation`; `POST .../{post}/reports` | `CandidateApiGateway`; discussion screens | `ApiDiscussionPostDto` | Course scope, replies, moderation, pagination, rate limits, offline/retry. |
| Announcements and audience-safe details | Candidate/course announcement GET routes | `CandidateApiGateway`; announcement screens | Announcement DTOs (confirm exact DTO contract) | Empty/error/loading, audience filtering, 403/404, safe deep-link reauthorization. |
| Notifications, read state, preferences, and push token | `/v1/candidate/notifications[/{id}]`, `PATCH` read, GET/PUT preferences, POST push token | `CandidateApiGateway`; `NotificationPreferencesCubit`; notification screens | `ApiNotificationDto`; preferences currently expect five flat Boolean categories | Account isolation, read rollback/retry, permission denial, push consent/token rotation, target authorization. |
| Device status/reset request | `GET /v1/candidate/device`; `POST /v1/candidate/device-reset-requests` | `CandidateApiGateway`; `CandidateApiCubit`; account/device screens | Device DTO and account-request response | Verified server status only; mismatch/blocked/pending state; request never locally rebinds device. |
| Settings and support ticket | `GET/PATCH /v1/candidate/settings`; `POST /v1/candidate/support-requests` | `AccountRequestsRepository`; `AccountRequestsCubit`; settings/support screens | Account-request response DTO | Server ticket ID only after acknowledgement; failures, duplicate-submit guard, validation. |
| Account deletion | `DELETE /v1/candidate/account` after recent-auth confirmation | Account/profile flow and repository (not implemented as a destructive operation) | Deletion request DTO to be confirmed | Approved retention, identity proof, Firebase coordination, session revocation, cancellation/confirmation UX. |
| App version/update policy | `GET /v1/app/version` | Version/update service boundary (confirm/create only after contract approval) | Version DTO to be confirmed | Trusted store URL, platform/version comparison, offline behavior, mandatory vs optional update. |

## Gate before Flutter real-mode integration

- [ ] Backend publishes versioned OpenAPI and HTTPS staging configuration; no production URL or credentials are committed.
- [ ] Firebase token issuer/audience/UID mapping, 401/403 behavior, device policy, and session expiry are verified.
- [ ] Every DTO field, nullability rule, error code, and pagination invariant matches `api_dto.dart` and the gateway.
- [ ] Fixtures cover unverified/pending/rejected/approved candidates; active/expired/revoked entitlements; matching/mismatched devices; and empty/loading/error cases.
- [ ] Every protected course/lecture/quiz/discussion/media route checks authorization server-side, including pasted deep links.
- [ ] Playback TTL/renewal, segment authorization, progress idempotency/reconciliation, completion policy, and quiz scoring are signed off.
- [ ] Notification audience/read state, push consent/rotation, support/device admin workflow, deletion policy, legal text, and store links are approved.
- [ ] Contract tests run against staging before a feature is marked integrated; API failure never falls back to release fixtures.

## Related handoff documents

- `BACKEND_ENDPOINT_HANDOFF.md` — proposed route-level contracts and wire rules.
- `backend_handoff/SCREEN_API_MAPPING.md` — per-screen endpoint mapping.
- `backend_handoff/USER_FLOWS.md` — candidate journeys and authorization boundaries.
- `backend_handoff/BACKEND_REQUIREMENTS.md` — server policy and acceptance requirements.
- `backend_handoff/SCREEN_CAPTURE_REPORT.md` — simulator capture inventory and fixture labeling.
