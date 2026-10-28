# Backend handoff checklist

**State:** No candidate API or Laravel repository was available in this Flutter workspace on 2026-10-27. The 45 method/path contracts in `MASTER_BACKEND_API_SPEC.md` are proposals requiring backend approval. Do not put secrets in this repository or in this document.

## P0 — Authentication and candidate identity

- [ ] Confirm Firebase project IDs for development/staging/production, Android/iOS app registrations and authorized domains. Share identifiers, not private keys.
- [ ] Implement Firebase Admin ID-token verification on every protected API request; validate signature, issuer, audience, expiry, revocation policy and account disabled state. Map UID to one candidate.
- [ ] Specify candidate provisioning after Firebase signup and idempotent `/v1/candidate/profile` bootstrap. Define behavior for a Firebase user with no candidate record.
- [ ] Define server session logout/revocation contract and 401 semantics. Confirm whether Firebase sign-out alone is sufficient or server device sessions must be invalidated.
- [ ] Provide staging API base URL, TLS certificate, CORS policy if web will reuse API, OpenAPI schema, error-code list, rate limits and test accounts. Supply secrets via approved secret manager only.
- [ ] Verify email verification/reset action links and delivery in staging; agree whether phone verification exists. Current mobile auth is Firebase Auth, not Laravel bearer auth.

## P1 — Profile, verification, and course entitlements

- [ ] Agree profile fields, validation, edit permissions and deletion of sensitive profile data.
- [ ] Implement private document upload/replacement, MIME/content/size checks, malware scan, storage lifecycle, reviewer approval/rejection, rejection reason and status audit trail.
- [ ] Create distinct candidate-course entitlement records with activation date, optional expiry and active/expired/revoked/suspended status. Admin activates individual courses; level membership never unlocks all courses.
- [ ] Expose paginated course catalog, assigned level metadata, candidate entitlements and My Courses. Confirm which catalog fields guests/pending candidates may see.
- [ ] Enforce approval, course entitlement and device binding in middleware/policies on every protected course, lecture and downstream operation, including direct URLs.
- [ ] Supply fixtures: incomplete profile, not submitted, pending, rejected, blocked, approved Level 1 and 2, multiple active courses, unsubscribed course, expired/revoked/suspended course.

## P2 — Lectures, secure media, and progress

- [ ] Implement course/lecture lists and detail contracts; include lecture IDs, duration, resources and availability.
- [ ] Define progress and resume write semantics, idempotency, position bounds, completion rule and cross-device sync behavior.
- [ ] Implement short-lived playback authorization that repeats identity, approval, entitlement and device checks. Return HTTPS signed media URL, expiry and resume position; define refresh and 403/410 cases.
- [ ] Provide staging protected media fixtures and quality/adaptive-streaming contract. Confirm AWS/S3/MediaConvert/CloudFront design with backend team; no such infrastructure is provisioned by this Flutter work.
- [ ] Confirm native screen-capture controls and watermark policy separately. Do not describe UI notices as DRM or complete capture prevention.

## P3 — Quizzes, discussions, notifications

- [ ] Deliver lecture-scoped quiz metadata/questions without correct answers, authoritative server scoring, configurable pass mark/attempt limit, history and review-release policy.
- [ ] Deliver lecture Ask and course conversation endpoints with strict ownership/scope, threaded replies, moderation states, reports, pagination and abuse controls.
- [ ] Deliver course announcements, candidate notification list/detail/read state, safe target types and notification preferences.
- [ ] Define push provider, token registration/rotation/deletion, consent and delivery failure behavior. A local notification list is not push delivery.
- [ ] Supply fixtures for quiz pass/fail/retry restriction, discussion pending/rejected content, empty lists, unread notifications and deep-link denial after entitlement revocation.

## P4 — Devices, support, account management, release readiness

- [ ] Implement server-owned single-device binding. Define device mismatch, session handoff, blocked account and admin-only reset flow; candidate reset endpoint creates a request only.
- [ ] Implement support ticket submission/status policy, account settings and candidate account deletion with recent authentication, retention/audit rules and Firebase user coordination.
- [ ] Implement public app-version policy with minimum/latest version, mandatory flag and verified App Store/Play Store URLs.
- [ ] Provide privacy/terms text approved for production, document retention/deletion policy, data export policy and operational contact channels.
- [ ] Run backend contract tests, entitlement escalation tests, direct-route/resource denial, upload cancellation/replay tests, media URL expiry tests, audit logging review and load testing.
- [ ] Confirm deployment environments, API observability, request IDs, alerting, backup/restore and incident ownership. No production deployment is authorized by this handoff.

## Flutter cutover inputs (no secret values here)

`API_MODE=real`, `API_BASE_URL` (staging HTTPS URL), Firebase project/app identifiers, Android/iOS Firebase config distributed through the existing platform process, approved OpenAPI file, test candidate IDs, media fixture IDs, upload policy and force-update store URLs. The Flutter app currently fails candidate API requests with `BackendUnavailableFailure` when real mode lacks a valid base URL; it does not replace them with demo results.
