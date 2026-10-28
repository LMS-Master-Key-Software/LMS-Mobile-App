# Production Screen UI Audit

Inventory source: [`COMPLETE_SCREEN_CATALOG.md`](COMPLETE_SCREEN_CATALOG.md),
limited to its 50 production routes (legacy and debug routes excluded).

**Audit scope:** this implementation changes shared theme tokens and shared
navigation, button, brand, and Dental screen-shell components. It does not claim
that each route has undergone a full local visual redesign or backend/device
validation. Every row below inherits the shared-system changes; locally
hardcoded styling and functional/backend gaps remain as noted. Screenshots are
only marked available after an actual simulator capture is checked in. The two
verification screenshots are real iPhone 16 Pro simulator captures; the email
field is blurred for privacy.

| ID | Production screen | Before → after | Changes applied | Remaining issues | Screenshot |
|---|---|---|---|---|---|
| S001 | Document Verification | Previous theme baseline → shared clinical theme | Theme and shared controls | Verify upload states, copy, and small-screen layout | Pending |
| S002 | Candidate Profile | Previous theme baseline → shared clinical theme | Theme and shared controls | Verify local form states and RTL | Pending |
| S003 | Candidate Profile Review | Previous theme baseline → shared clinical theme | Theme and shared controls | Mock-only flow; verify production review data | Pending |
| S004 | Verification Status | Previous theme baseline → shared clinical theme | Theme and shared status colors | Backend status mapping and visual QA | Pending |
| S005 | Candidate Welcome | Previous theme baseline → shared clinical theme | Theme and shared controls | Mock-only content; local QA pending | Pending |
| S006 | Forgot Password | Existing auth UI → shared clinical theme | Theme and accessible shared buttons | Firebase flow unchanged; screenshot QA pending | Pending |
| S007 | Login | Existing auth UI → shared clinical theme | Theme and accessible shared buttons | Firebase flow unchanged; screenshot QA pending | Pending |
| S008 | Onboarding | Existing branded UI → shared clinical theme | Theme; existing illustration retained | Illustration contains local colors; RTL/device QA pending | Pending |
| S009 | Change Password | Existing auth UI → shared clinical theme | Theme and accessible shared buttons | Firebase flow unchanged; screenshot QA pending | Pending |
| S010 | Reset Password | Existing auth UI → shared clinical theme | Theme and accessible shared buttons | Firebase flow unchanged; screenshot QA pending | Pending |
| S011 | Signup | Existing auth UI → shared clinical theme | Theme and accessible shared buttons | Firebase flow unchanged; screenshot QA pending | Pending |
| S012 | Splash | Existing branded UI → shared clinical theme | Theme and brand mark | Splash illustration retains local colors; QA pending | Pending |
| S013 | Verify Email | Previous theme baseline → shared clinical theme | Theme and accessible shared buttons | Firebase flow unchanged; screenshot QA pending | [Before](ui_ux_review/screenshots/verify-email-before.png) / [After](ui_ux_review/screenshots/verify-email-after.png) |
| S014 | Dental Home tab | Previous theme baseline → shared clinical theme | Theme and theme-aware bottom navigation | Mock data; screen-specific QA pending | Pending |
| S015 | Dental Level tab | Previous theme baseline → shared clinical theme | Theme and theme-aware bottom navigation | Mock data; screen-specific QA pending | Pending |
| S016 | Dental Learning tab | Previous theme baseline → shared clinical theme | Theme and theme-aware bottom navigation | Backend progress; screen-specific QA pending | Pending |
| S017 | Dental Discussions tab | Previous theme baseline → shared clinical theme | Theme and theme-aware bottom navigation | Mock/backend state; screen-specific QA pending | Pending |
| S018 | Dental Profile tab | Previous theme baseline → shared clinical theme | Theme and theme-aware bottom navigation | Screen-specific QA pending | Pending |
| S019 | Dental Dashboard | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Mock data; screen-specific QA pending | Pending |
| S020 | Dental Learning History | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Backend progress; screen-specific QA pending | Pending |
| S021 | Level Library | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Entitlement/backend data; QA pending | Pending |
| S022 | Dental Module | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Entitlement/backend data; QA pending | Pending |
| S023 | My Level | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Mock data; screen-specific QA pending | Pending |
| S024 | Content Protection | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Verify platform-specific protection messaging | Pending |
| S025 | Dental Lecture | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Live lecture contract; visual/device QA pending | Pending |
| S026 | Dental Player | Previous theme baseline → shared clinical theme | Theme; existing player/security flow preserved | Fullscreen, landscape, and real playback QA pending | Pending |
| S027 | Dental Quiz | Previous theme baseline → shared clinical theme | Theme and shared controls | Backend quiz contract; answer-state QA pending | Pending |
| S028 | Dental Quiz Result | Previous theme baseline → shared clinical theme | Theme and semantic status palette | Do not use mock scores; backend contract/QA pending | Pending |
| S029 | Dental Conversation | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Discussion API and empty/error state QA pending | Pending |
| S030 | Dental Ask | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Discussion API and empty/error state QA pending | Pending |
| S031 | Dental Ask Detail | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Discussion API and RTL QA pending | Pending |
| S032 | Dental Ask Compose | Previous theme baseline → shared clinical theme | Theme and accessible shared controls | Submission contract and keyboard QA pending | Pending |
| S033 | Dental Announcements | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Backend feed unavailable | Pending |
| S034 | Announcement Detail | Previous theme baseline → shared clinical theme | Theme and responsive Dental shell | Backend feed unavailable | Pending |
| S035 | Notifications | Previous theme baseline → shared clinical theme | Theme and shared status colors | Backend feed unavailable | Pending |
| S036 | Notification Detail | Previous theme baseline → shared clinical theme | Theme and shared status colors | Backend feed unavailable | Pending |
| S037 | Notification Settings | Previous theme baseline → shared clinical theme | Theme and shared controls | Verify persistence and RTL | Pending |
| S038 | About Academy | Previous theme baseline → shared clinical theme | Theme and shared typography | Content/legal accuracy and local QA pending | Pending |
| S039 | Auth Required | Previous theme baseline → shared clinical theme | Theme and accessible shared buttons | Verify copy and entry navigation | Pending |
| S040 | Device Info | Previous theme baseline → shared clinical theme | Theme and shared status colors | Backend device contract unavailable | Pending |
| S041 | Legal Document | Previous theme baseline → shared clinical theme | Theme and shared typography | Approved legal copy required | Pending |
| S042 | Account Deletion | Previous theme baseline → shared clinical theme | Theme and destructive-action styling | Backend deletion contract and confirmation QA | Pending |
| S043 | Edit Profile | Previous theme baseline → shared clinical theme | Theme and shared fields/buttons | Verify save/error states and RTL | Pending |
| S044 | Account Settings | Previous theme baseline → shared clinical theme | Theme and shared controls | Verify settings persistence and RTL | Pending |
| S045 | Help Support | Previous theme baseline → shared clinical theme | Theme and shared typography | Verify support content and links | Pending |
| S046 | Contact Support | Previous theme baseline → shared clinical theme | Theme and accessible shared controls | Backend and keyboard state QA pending | Pending |
| S047 | FAQ | Previous theme baseline → shared clinical theme | Theme and shared typography | Verify long-text/RTL behavior | Pending |
| S048 | Application Status | Previous theme baseline → shared clinical theme | Theme and shared semantic status colors | Verify each real status/route | Pending |
| S049 | Update Required | Previous theme baseline → shared clinical theme | Theme and shared controls | Verify platform/update flow | Pending |
| S050 | Unknown Route | Previous theme baseline → shared clinical theme | Theme and shared error-state palette | Verify router error builder on device | Pending |

No legacy, debug-only, or backend feature behavior was changed as part of this
screen-scope pass.
