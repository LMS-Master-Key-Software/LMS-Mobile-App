# Master Key Academy — Flutter completion status

**Date:** 2026-10-27. **Scope:** remaining candidate-side work only; authentication, Firebase session handling, auth routes, legacy and debug screens were left unchanged.

## Newly completed Flutter work

- Support and device-reset requests now use a repository contract and `AccountRequestsCubit`. Real mode calls the existing typed candidate API gateway and displays loading, failure, and acknowledged success. Debug mock mode remains explicitly local; it does not reset a device or create a server ticket. Account-deletion contact uses the support-request subject and does not claim deletion.
- Real mode no longer presents sample notifications, course announcements, or a fabricated registered-device status as server data. These screens show an explicit unavailable state until their APIs are connected. Debug mock content remains available for local development.
- Notification preference switches cannot be changed in real mode until server preferences have loaded successfully. Failed writes restore the prior values and disable editing pending a successful refresh.
- Quiz answer review handles an attempt with absent or invalid saved answers without crashing; it shows an unavailable review state instead.
- Added English and Arabic copy for the new failure and unavailable states.

## Remaining incomplete Flutter work

- Real candidate screens still need authorized course/lecture catalog data, per-course progress, signed playback, quiz delivery/scoring, Ask/conversation data, notifications/announcements, and device status bound to verified API responses. Existing gateway contracts are proposed; these views deliberately do not substitute demo data in real mode.
- Real notification and announcement lists/details currently show an unavailable state. Fetch, pagination, read state, error retry, and push registration need backend contracts verified before wiring complete UI behavior.
- Account deletion remains a request preparation/support path. Direct deletion needs approved retention wording, reauthentication policy, and a verified backend endpoint. Legal copy and About version metadata also remain unapproved or static.
- Four older navigation tests assume unauthenticated guest access to course/Dental screens. They need updated authenticated test fixtures or revised expectations; auth behavior was not changed in this task.

## Backend-only blockers

- No verified candidate API or server responses for reviewer approval, document status, individual course activation/revocation, device binding, content authorization, media, quiz scoring, discussions, notifications, support tickets, or deletion.
- The server must enforce verification, **individual course entitlements**, device/session restrictions, and all protected reads and writes. A level assignment alone must never grant course access. Local mock authorization and playback controls are demonstration behavior only.
- Real video delivery, push delivery, native capture controls, and approved legal/account-deletion policies cannot be claimed from the Flutter UI.

## Verification

- Targeted `account_requests_cubit_test.dart` and `backend_api_contract_test.dart`: **11 passed**. These cover support submission/failure, device-reset failure, typed API errors, and notification preference real-mode isolation.
- `flutter analyze`: **passed, no issues**.
- Full `flutter test`: **99 passed, 4 failed** (`guest_entry_test.dart`, `dental_home_tabs_test.dart`, `dental_lecture_navigation_test.dart`, `dental_navigation_test.dart`). The failing tests expect guest/demo navigation that is no longer available under the current sign-in requirement; no authentication code was modified to satisfy those stale expectations.
- English and Arabic translation JSON parsed successfully.

**Ready for real API integration:** **PARTIAL.** Shared transport, Firebase token handoff, typed candidate gateway, mock/real isolation, and new account-request repository boundaries are in place. The 50-screen candidate application is **not production-ready** until the backend is available, candidate screens consume verified server contracts, and the four navigation tests are reconciled with the approved authentication flow.
