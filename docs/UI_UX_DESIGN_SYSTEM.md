# Master Key Academy UI/UX Design System

## Brand direction

Clinical navy and teal establish a calm, academic tone while the restrained gold
tertiary color keeps the existing academy identity recognizable. Light mode is
the production target. No authentication, access, learning, or backend behavior
is changed by these visual tokens.

## Semantic colors

| Token | Light value | Use |
|---|---|---|
| Primary / on-primary | `#12304A` / white | Main actions, selected navigation, key emphasis |
| Secondary / on-secondary | `#087F8C` / white | Clinical teal accents and focus |
| Tertiary / on-tertiary | `#946100` / white | Restrained gold brand accent |
| Background | `#F6F9FB` | App canvas |
| Surface | white | Cards, fields, dialogs |
| Surface variants | `#F0F4F6` to `#DDE6EB` | Neutral grouping, disabled and track surfaces |
| Text primary / secondary | `#172B3A` / `#526777` | Main content and supporting labels |
| Border / divider | `#DFE7EC` | Separation and control outlines |
| Success | `#168568` | Confirmed states |
| Warning | `#8A5A00` | Attention states |
| Error | `#C53D45` | Errors and destructive actions |
| Info | `#1268A7` | Informational states |
| Focus | `#087F8C` | Focus ring, cursor, selection |
| Skeleton / overlay | `#E8EEF2` / `#990B2238` | Loading and modal overlays |

Course, verification, quiz, and media statuses should use these semantic colors
with text or icons as well; color alone is not a status indicator. The semantic
extension is available as `context.appColors`.

## Typography

`TextTheme` provides the shared display, headline, title, body, and label scale.
Body text uses 16/14/12 logical-pixel sizes with generous line height; UI labels
are 14/12 logical pixels. Letter spacing is neutral to preserve Arabic shaping
and mixed-direction text. Components should inherit theme text styles and must
not clamp system text scaling.

There are no bundled font files or documented font licenses in this project.
The app therefore uses platform-native sans-serif defaults (Android Roboto and
iOS system sans) and the platform Arabic fallback/shaping implementation.
No remote font fetching or unverified font assets were introduced.

## Spacing, shape, elevation

- Spacing scale: 2, 4, 8, 12, 16, 20, 24, 32, 40, 48, 64.
- Semantic page padding: 16; card padding: 16; form field gap: 12.
- Shape scale: 4, 8, 12, 16, 24, and pill. Buttons use 12; inputs 12; cards
  16; dialogs 24.
- Cards use a neutral outline and restrained shared shadow. Avoid glow, heavy
  blur, and decorative elevation.

## Iconography and components

Use the existing Material/Remix icon choices consistently; do not introduce a
second icon package or emoji. Use directional back affordances for navigation.
Shared app buttons and icon buttons expose semantic action labels, keep a
minimum 44–48 logical-pixel target, honor disabled/loading states, and respect
the reduced-motion preference. The bottom navigation now uses theme colors and
a quiet selected state. `MedicalScreen` caps content at 960 logical pixels and
uses directional padding for RTL.

Prefer the existing `App*` widgets and semantic theme tokens. Do not duplicate
feature-specific component systems or replace API states with sample data.

## Accessibility and localization

- Preserve system text scaling; allow controls to grow for two-line labels.
- Keep keyboard/focus colors visible and pair status colors with textual/icon
  cues.
- Keep layout padding directional and use Flutter's localized back icon.
- Support English/Arabic through existing `easy_localization`; no translation
  text has been generated or replaced in this change.
- Honor `MediaQuery.disableAnimationsOf(context)` for button and navigation
  feedback.

## Implementation boundary

The global theme and reusable widgets apply across routed screens, but this
change does not certify every screen's local hardcoded styling, Arabic copy,
backend state, or device-specific layout. See
[`UI_UX_SCREEN_AUDIT.md`](UI_UX_SCREEN_AUDIT.md) and
[`UI_UX_FINAL_IMPLEMENTATION_REPORT.md`](UI_UX_FINAL_IMPLEMENTATION_REPORT.md)
for the verified scope and remaining QA.
