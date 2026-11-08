# Master Key Academy — Backend Integration Final Report

**Date:** 2026-11-04  
**API host:** `https://clinic.rcvryclub.tech/api`  
**OpenAPI version:** 1 (`openapi: 3.1.2`)

## 1. What was integrated

The app now selects a Laravel-backed auth data source when `API_MODE=real` and a valid
HTTPS `API_BASE_URL` is configured:

| App flow | HTTP request | Result |
|---|---|---|
| Sign in | `POST /v1/auth/login` | Stores bearer token and signed-in user |
| Restore session | `GET /v1/me` | Rehydrates the session from the server |
| Initial password | `POST /v1/auth/initial-password` | Used by the in-app change-password screen |
| Sign out | `POST /v1/auth/logout` | Clears the local token even if the server rejects the call |

Additional behavior:

- The bearer token is stored in secure storage and attached as
  `Authorization: Bearer <token>` together with `X-Device-Id` and `X-Device-Platform`.
- A 401/403 on `/v1/me` clears the stored token and expires the local session.
- `password_changed_at == null` from `/v1/me` routes the candidate to the initial-password screen;
  a non-null value lets them continue to the home flow.
- A `403` response with `error.code = PASSWORD_CHANGE_REQUIRED` is mapped to
  `PasswordChangeRequiredFailure` and also routes to the initial-password screen.
- Unsupported account features (sign-up, forgot/reset password, email verification,
  profile update) now fail with an explicit "not available on the connected backend yet"
  failure instead of calling non-existent routes.
- If no real API is configured, development/demo mode still falls back to Firebase Auth.

### Environment

`.env` (git-ignored) now contains:

```env
API_BASE_URL=https://clinic.rcvryclub.tech/api
API_MODE=real
```

## 2. Endpoint coverage

| Published endpoint | Implemented | Notes |
|---|---|---|
| `POST /v1/auth/login` | Yes | Token/user extraction supports common Sanctum envelopes |
| `POST /v1/auth/logout` | Yes | Local session is always cleared |
| `POST /v1/auth/initial-password` | Yes | Wired to the existing change-password UI |
| `GET /v1/me` | Yes | Used for session restore and initial-password gate |
| Any course/content endpoint | No | Not present in the published OpenAPI document |

The candidate content repository still targets proposed routes such as
`/v1/courses`, `/v1/candidate/courses`, `/v1/candidate/profile`, `/v1/levels`, quizzes,
discussions and announcements. Those routes are **not implemented** on the connected
backend and currently return 404 in real mode.

## 3. Verification

| Check | Result |
|---|---|
| `flutter analyze` | Clean |
| `flutter test` | 138 tests passed |
| New auth contract tests | 5 passed (`test/laravel_auth_data_source_test.dart`) |
| Initial-password gate tests | 2 passed (`test/account_flags_test.dart`) |
| Failure mapping tests | 6 passed (`test/failure_test.dart`) |
| `flutter build apk --debug` | Built `build/app/outputs/flutter-apk/app-debug.apk` |

The new tests verify request paths, payloads, bearer attachment, token persistence,
logout cleanup and explicit failure for unsupported features.

## 4. Live API verification (2026-11-04)

Test account: `local.second.candidate@example.com` (password not stored in this report).

With TLS verification disabled only for the diagnostic (`curl -k`):

- `POST /v1/auth/login` → **200**
  - returns `data.token`, `data.token_type = Bearer`
  - returns `data.password_change_required = true`
  - returns `data.user` with `status = pending` and `password_changed_at = null`
- `GET /v1/me` with that token → **403**,
  `error.code = PASSWORD_CHANGE_REQUIRED`
- `POST /v1/auth/logout` with that token → **403** with the same code

The login envelope matches the client parser. The app now detects the 403
code and routes to the initial-password screen instead of showing a generic error.
The initial-password request was **not executed** against the real account to avoid
changing the supplied test password.

A normal Dart `HttpClient` request (no certificate bypass) fails with:

```text
HandshakeException: CERTIFICATE_VERIFY_FAILED: application verification failure
```

## 5. Blockers (must be fixed by backend/infra)

1. **TLS certificate does not cover the API hostname.**
   `clinic.rcvryclub.tech` presents a certificate whose SAN only contains
   `rcvryclub.tech` and `www.rcvryclub.tech`.
   Standard clients (Flutter/Dio/Android/iOS) reject the connection with a certificate
   hostname mismatch. `curl` fails with code 60; only `curl -k` reaches the routes.
   **Fix:** issue/install a certificate that includes `clinic.rcvryclub.tech`, or move the
   API under a hostname already covered by the certificate. Do not add a
   certificate-bypass callback to the app.

2. **Only auth is implemented.**
   There are no profile, level, course, lecture, playback, progress, quiz, discussion,
   announcement, notification or device endpoints in the published contract. Real-mode
   content screens cannot work until those contracts exist.

3. **Initial-password flow must be completed before `/v1/me` or logout works.**
   That is now handled in the app, but it means session restore is unavailable until the
   candidate changes the initial password at least once.

4. **`/v1/me` does not expose an email-verification flag.**
   The app therefore does not force email verification for this backend.

## 6. Recommended next steps

1. Fix the certificate SAN for `clinic.rcvryclub.tech`.
2. Add candidate profile, level, course, lecture, progress, quiz, discussion and
   notification endpoints to the OpenAPI document, or enable mock/demo content in the app
   until they exist.
3. Publish a successful login response example and provide one test account.
4. Decide whether `/v1/auth/initial-password` is the only password endpoint; if normal
   password changes are required, add a separate contract.
