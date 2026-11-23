# App screenshots

Captured on an iPhone 16e simulator (1170 × 2532), English locale.

| Folder | Theme |
|---|---|
| `light/` | 41 screens, light theme |
| `dark/` | the same 41 screens, dark theme |

## How they were made

`flutter drive --driver=test_driver/app_screenshots.dart \
  --target=integration_test/app_screenshots_test.dart \
  -d <simulator-id> --dart-define=CAPTURE_THEME=light|dark`

The harness mounts the production `StateWrapper`, so it uses the same
provider tree the app ships with and cannot drift as cubits are added.

## What the content is

Identity is a local fake and content comes from `assets/mock_api/*.json`.
The Laravel API cannot be signed into today: real mode fails on the
server's incomplete TLS chain, and there is no auth fixture for mock mode.

Empty states in these frames are **real**, not missing data — Announcements
and lecture Q&A resolve to an empty list on purpose until their endpoints
are delivered.

Two caveats on specific frames:

- `23_module`, `24_lecture` and `25_lecture_ask` show the **mock-mode**
  screens, not the API-backed ones. Those screens branch on
  `apiRuntime.mode == real`, which cannot be combined with fixture content
  without a temporary local flag.
- `22_level_completed` renders from a fixture pin, not a server-confirmed
  completion.
