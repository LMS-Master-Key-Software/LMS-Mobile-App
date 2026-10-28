# Authentication Implementation Report

**Date:** 2026-10-26  
**Project:** `cources` (`com.example.cources`)  
**Stack:** Flutter BLoC, GoRouter, custom Dio backend  
**Status:** Client flows implemented and tested; backend contract and server-side controls remain unverified.

## Executive Summary

The client-side authentication and account system is implemented against an assumed custom Laravel-style API. Registration, email verification, login, password recovery/change, session restoration, protected routing, account settings, and profile updates are wired into the existing app without breaking the completed navigation or guest course journeys.

Firebase is **not** used. No Firebase dependencies are declared in `pubspec.yaml`. The backend is unavailable from this workspace, so API behavior, email delivery, single-device enforcement, and real entitlements cannot be verified.

## Status Legend

| Status | Meaning |
|---|---|
| `VERIFIED` | Exercised by automated tests or a successful build in this workspace |
| `IMPLEMENTED BUT UNVERIFIED` | Code exists and analyzes, but requires a real backend/device to confirm behavior |
| `MOCK` | Demo/local state only; not authoritative production behavior |
| `BLOCKED` | Cannot be completed or confirmed without backend/platform work |
| `TODO` | Not implemented |

## Status Matrix

| Area | Status | Notes |
|---|---|---|
| Registration UI and client flow | `VERIFIED` | Widget/unit tests and iOS build pass |
| Login and guest entry | `VERIFIED` | Session-based redirects tested |
| Email verification UI and resend cooldown | `VERIFIED` | OTP/token request flow implemented |
| Forgot/reset password UI | `VERIFIED` | Token is supplied through route query parameters |
| Change password UI | `VERIFIED` | Requires an authenticated session |
| Profile update client flow | `VERIFIED` | Awaits profile API and falls back locally on failure |
| Session state and auth guards | `VERIFIED` | Unit/widget tests cover protected redirects |
| Secure bearer-token storage | `IMPLEMENTED BUT UNVERIFIED` | Requires real secure-storage runtime on device |
| Backend auth endpoints | `IMPLEMENTED BUT UNVERIFIED` | Endpoint paths and payloads are assumptions |
| Email delivery and deep links | `BLOCKED` | Requires backend email plus universal/App Links setup |
| Single-device enforcement | `BLOCKED` | Client sends device headers; server must bind and enforce |
| Candidate profile/verification data | `MOCK` | `CandidateCubit` demo state remains |
| Course entitlements/purchases | `MOCK` | Existing demo state is not server-authoritative |
| Google/social sign-in | `TODO` | Button explicitly reports that social sign-in is unavailable |
| Firebase Authentication | `TODO` | Not selected or installed; intentionally not added |
| iOS simulator build | `VERIFIED` | `flutter build ios --simulator --debug --no-codesign` succeeded |

## Delivered Client Work

### Authentication flows

- `lib/src/features/auth/presentation/screens/login_screen.dart`
  - Email/password validation, error banner, loading state, toast feedback.
  - Preserves a validated `from` destination.
  - Google button is intentionally unavailable and shows a localized notice.
  - Continue-as-guest returns to the public home flow.
- `signup_screen.dart`
  - Name/email/password/confirmation validation.
  - Requires terms acceptance and acknowledgement of the single-device policy.
  - New registrations are treated as unverified until the backend confirms verification.
- `verify_email_screen.dart`
  - Supports a six-digit OTP or a token supplied by a verification link.
  - Auto-submits a token from the route query.
  - Resend action with a 60-second client cooldown.
  - Refreshes the session after successful verification.
- `forgot_password_screen.dart`
  - Sends a reset request without revealing whether an account exists.
  - Shows inline success/error state instead of navigating away.
- `reset_password_screen.dart`
  - Requires email and token from the reset route.
  - Applies the shared password policy and confirmation validation.
- `change_password_screen.dart`
  - Requires current password, new password, and confirmation.
  - Available from account settings behind `AuthGate`.

### State and repository layer

- `AuthBloc` was rewritten without `BuildContext`.
  - Sealed `AuthInitial`, `AuthLoading`, `AuthSuccess`, and `AuthFailure` states.
  - `AuthOperation` identifies login, signup, verification, resend, forgot, reset, change, and update flows.
  - Requests are ignored while another operation is loading.
- `SessionBloc` supports:
  - `SessionUnknown`
  - `SessionAuthenticated`
  - `SessionEmailUnverified`
  - `SessionUnauthenticated`
- Session subscription is established before the restore check to avoid missing an auth event during startup.
- `AuthRepositoryImpl` maps data models to `AppUser`, fills missing email/name from request context where safe, and preserves an explicit backend `emailVerified: false`.
- Use cases were added for resend, verify, forgot, reset, change password, and profile update.

### Session and route protection

- `RouteAccess` centralizes protected destinations:
  - `/profile` and descendants
  - `/my-learning`
  - `/certificates`
  - `/certificate/` and paths ending in `/certificate`
- `AuthGate` blocks account-only routes while the session is unknown, redirects unauthenticated users to login, and sends unverified users to email verification.
- `SessionListenerWrapper` handles session changes:
  - Guests are not forced through onboarding.
  - Authenticated users leaving auth routes go to a safe `from` destination or home.
  - Unverified users are routed to verification.
  - Unauthenticated users requesting protected routes are routed to login.
- Return locations must be local absolute paths. Protocol-relative and external URLs are rejected.
- Added routes:
  - `/verify-email`
  - `/reset-password`
  - `/profile/change-password`

### Token and device identity

- `AuthTokenStore` persists a bearer token in secure storage under `auth.access_token`.
- `AuthTokenInterceptor` adds:
  - `Authorization: Bearer <token>`
  - `X-Device-Id: <stable install id>`
  - `X-Device-Platform: <platform>`
- `DeviceIdentityService` creates and persists a random installation identifier.
- The device identifier is only an identifier. It is not attestation and does not provide security unless the backend binds it to the account and rejects mismatches.
- No persistent cookie jar is configured. The API must return a bearer token; cookie-only sessions are currently unsupported.

### Account UI

- Account settings displays the current session identity, verification status, verification action, change-password action, and logout.
- Logout clears local auth state even when the server is unreachable.
- Edit profile calls the profile API for authenticated users and reports failure while retaining the current local values.

## Assumed Backend Contract

All endpoints below are **implemented but unverified**. The backend must confirm or change them.

| Method | Path | Request | Expected response |
|---|---|---|---|
| `POST` | `/auth/login` | `email`, `password` | User and/or bearer token |
| `POST` | `/auth/signup` | `name`, `email`, `password`, `device_name` | User and/or bearer token |
| `GET` | `/auth/me` | Bearer token | Current user |
| `POST` | `/auth/email/verification-notification` | `email` | Success |
| `POST` | `/auth/email/verify` | `email`, optional `code` or `token` | User and/or bearer token |
| `POST` | `/auth/forgot-password` | `email` | Success |
| `POST` | `/auth/password/reset` | `email`, `token`, `password`, `password_confirmation` | Success |
| `POST` | `/auth/password` | `current_password`, `password`, `password_confirmation` | Success |
| `PATCH` | `/auth/profile` | `name` | Updated user |
| `POST` | `/auth/logout` | Bearer token | Success |

The client accepts tokens named `token`, `access_token`, `auth_token`, or `api_token`, including nested `data`/`auth` containers. User payloads may be top-level or nested under `data.user`, `user`, or `data`.

### Required user fields

- `id`: required for a usable session.
- `email`: strongly expected; login/signup can fall back to the submitted email.
- `name`: optional.
- Verification state: one of `email_verified_at`, `email_verified`, `emailVerified`, or `verified`.
  - `null` means the API did not expose verification state.
  - Explicit `false` blocks verified-only flows.
  - Only the backend should be authoritative for this value.

## Password Policy

The shared client policy is:

- Minimum 8 characters.
- At least one letter.
- At least one number.

The backend must enforce the same or a stronger policy, plus rate limiting and breached-password checks if required.

## Routing Behavior

| State | Destination requested | Behavior |
|---|---|---|
| Unknown | Any | Protected routes show a loading gate |
| Unauthenticated | Public route | Allowed |
| Unauthenticated | Protected route | Redirect to `/login?from=...` |
| Authenticated | Auth entry route | Redirect to safe `from` or home |
| Authenticated | Protected route | Allowed |
| Email unverified | Any except verification | Redirect to `/verify-email?email=...&from=...` |
| Email unverified | Verification route | Allowed |
| Authenticated | Verification route | Redirect away by session listener |

Candidate demo routes and existing guest course journeys remain public. They are not proof of authorization and must not be used for real paid content access.

## Verification Evidence

Run from the repository root:

```bash
flutter analyze lib/src lib/main.dart test
flutter test
flutter build ios --simulator --debug --no-codesign
```

Results in this workspace:

- `flutter analyze`: **No issues found**
- `flutter analyze lib/src lib/main.dart test`: **No issues found**
- `flutter test`: **58 tests passed**
- iOS simulator build: **succeeded**, output at `build/ios/iphonesimulator/Runner.app`

`analysis_options.yaml` excludes the unused `lib/firebase_options.dart` and `lib/dataconnect_generated/**` artifacts left by the generator. Firebase is not installed. Remove those excludes if Firebase is deliberately added later.

Tests added or updated include:

- Repository mapping, signup verification fallback, verification refresh, explicit-false preservation, and failure propagation.
- `AuthBloc` success/failure/loading/operation behavior.
- `SessionBloc` restore, unverified state, stream updates, logout, and refresh.
- Password/email/OTP validators.
- Protected-route policy and return-location safety.
- `AuthGate` redirects for signed-out, verified, and unverified users.
- Auth screen build smoke tests.

These tests do not exercise real HTTP, email delivery, secure storage plugins, universal links, or server authorization.

## Blocked and Remaining Work

### P0 - Backend and security

- Confirm or replace every assumed endpoint and payload.
- Decide the token strategy: bearer token, cookie session, or both. Add a cookie manager if cookie sessions are required.
- Implement token expiration/refresh handling and server-side revocation.
- Enforce verification in the backend, not only in the client.
- Enforce single-device binding server-side using `X-Device-Id`, account identity, and a documented replacement/revocation policy. A copied client header must not be sufficient to take over an account.
- Enforce course entitlements and certificate access on the server. Do not rely on client route guards or demo state.
- Confirm HTTPS-only transport and certificate validation.

### P0 - Data contracts

- Return a consistent user object from login, signup, `/auth/me`, verification, and profile update.
- Return a stable machine-readable error format so server error messages can be localized.
- Document rate limits for login, signup, verification resend, forgot-password, and password change.

### P1 - Email and deep links

- Configure iOS Universal Links and Android App Links for verification and reset routes.
- Document reset-token lifetime, one-time use, and invalidation.
- Decide whether verification uses OTP, link token, or both, and enforce expiry.
- Add resend throttling and audit logging on the server.

### P1 - Product gaps

- Candidate profile, verification, device, and entitlement demo data remain `MOCK`.
- Google/social sign-in is not implemented.
- Account deletion, session listing, and sign-out-all-devices are not implemented.
- No manual real-device accessibility or RTL verification has been completed for the new auth screens.

## Configuration

`API_BASE_URL` must be set in `.env` before real API use. It is currently empty by default.

Do not commit production secrets. Native universal-link/App Links configuration is outside the client auth implementation and remains blocked until the backend domain and association files are available.
