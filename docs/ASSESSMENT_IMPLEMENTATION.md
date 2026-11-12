# Candidate Assessment System — Flutter implementation

The app implements the attempt-scoped assessment contract for lecture quizzes,
module exams, and level final exams. The implementation lives in
`lib/src/features/assessments` and does not depend on the legacy dental
assessment stack, which remains only as a compatibility path.

## Scope

Supported flows:

- Discover assessment ids from the learning, module, and lecture payloads.
- Load an assessment and start or resume an attempt idempotently.
- Render the immutable question snapshot returned by the attempt.
- Persist each answer through the attempt answer endpoint.
- Enforce the server deadline with a countdown and automatic submit.
- Submit once and load the server-graded result.
- Open the review only when the policy and server allow it.

Not implemented on the client:

- Grading, pass/fail decisions, attempt-limit decisions, eligibility decisions,
  certificate issuance, or correct-answer disclosure.
- Timer enforcement on the server. The client timer is a UX aid; `expires_at` is
  authoritative and must also be enforced by Laravel.

## API usage

| Flow | Request |
|---|---|
| Load assessment | `GET /v1/assessments/{assessment}` |
| Start or resume | `POST /v1/assessments/{assessment}/attempts` |
| Reload attempt | `GET /v1/attempts/{attempt}` |
| Save answer | `PUT /v1/attempts/{attempt}/answers/{question}` |
| Submit | `POST /v1/attempts/{attempt}/submit` |
| Load result | `GET /v1/attempts/{attempt}/result` |
| Load review | `GET /v1/attempts/{attempt}/review` |

The shared `BackendApiClient` and `ApiContract` are used for all requests. The
Dio base URL already includes `/api`, so the paths above intentionally start
with `/v1`.

## Architecture

```text
lib/src/features/assessments/
├── data/
│   ├── models/assessment_models.dart
│   └── repositories/api_assessment_repository.dart
├── domain/
│   ├── entities/
│   ├── repositories/assessment_repository.dart
│   └── usecases/assessment_usecases.dart
└── presentation/
    ├── bloc/
    ├── screens/
    └── widgets/
```

- Domain entities are pure Dart and contain no JSON or Flutter dependencies.
- DTOs parse the `data` envelope and tolerate both wrapped and unwrapped payloads
  for resilience during backend rollout.
- The repository returns `FutureEither<T>` and never leaks `DioException` into
  the UI.
- Use cases are thin single-purpose adapters over the repository.
- Cubits depend on use cases and expose request/action state separately.

## Attempt lifecycle

1. `assessment_screen` loads the assessment.
2. Start/resume returns the active attempt, or a submitted attempt that should
   route directly to the result.
3. The attempt snapshot supplies question order, options, saved answers, and
   `expires_at`.
4. Selecting an option updates the UI immediately, then persists it with
   `PUT .../answers/{question_id}`. The UI tracks per-question saving state.
5. A failed save restores the previously persisted answer and shows the failure.
6. If the server deadline has already passed when the attempt is resumed, the
   client auto-submits immediately.
7. The countdown calls `checkExpiry`; it emits the expired state, disables
   editing, and submits at most once.
8. Submit success exposes `submittedAttemptId`; the screen replaces itself with
   the result route.
9. The result screen loads the server result and offers review only when
   `review_available` is true.
10. A `409 REVIEW_NOT_AVAILABLE` response is rendered as the locked review state.

## Contract-sensitive decisions

- Assessment and attempt ids are strings. Question and option ids are `int`
  because the new contract example uses numeric option ids such as `123`.
- Answer payloads use `selected_option_ids: [optionId]`. The current UI is
  single-choice even though the endpoint supports an array.
- `questions[].id` is the snapshot id; `questions[].question_id` is used for
  answer URLs and local answer maps.
- `attempts_remaining: null` is displayed as unknown. It is never treated as
  unlimited.
- `expires_at: null` means untimed; no countdown is rendered.
- `percentage` accepts a JSON number or decimal string such as `"87.50"`.
- A missing percentage is derived from server-provided score and total for
  display only. The pass/fail decision always comes from the server.
- Review policy accepts `after_pass_or_exhausted` and `never`; unknown values
  degrade to the locked path.
- A `REVIEW_NOT_AVAILABLE` failure is identified through `Failure.code`, which
  extracts the machine-readable code from the error envelope.

## Assessment discovery

Assessment ids are optional additions to existing payloads:

| Payload | Field |
|---|---|
| Level | `final_exam_assessment_id` |
| Module | `exam_assessment_id` |
| Lecture summary/detail | `quiz_assessment_id` |

The client also accepts `assessment_id` as a fallback. Module and level entry
buttons use the new route only when an id is available. The legacy route is used
only when the debug/demo feature flag is enabled.

## Navigation

Routes are registered in `lib/src/routing/app_router.dart`:

| Name | Path |
|---|---|
| `candidateAssessment` | `/assessments/:assessment` |
| `candidateAssessmentResult` | `/assessments/:assessment/attempts/:attempt/result` |
| `candidateAssessmentReview` | `/assessments/:assessment/attempts/:attempt/review` |

Each route creates its own cubit through `BlocProvider`; the repository is
provided once in `state_wrapper.dart`.

## Failure handling

- Network, authorization, throttling, validation, and server failures are mapped
  through the existing `Failure` hierarchy.
- Inline action failures do not replace a loaded attempt.
- The timer and submitted state are never lost because of an answer-save error.
- Review access failure is a locked state, not a generic error.
- No tokens, request headers, or raw response bodies are logged.

## Localization

All new UI strings are under `assessment.*` in
`assets/translations/en.json` and `assets/translations/ar.json`. Regenerate the
typed locale keys after editing translations:

```bash
flutter pub run easy_localization:generate -S assets/translations \
  -O lib/src/core/i18n -o locale_keys.g.dart
```

## Verification

```bash
dart format lib test
flutter analyze
flutter test
```

Assessment-focused tests:

- `test/assessment_models_test.dart` — envelopes, nullable attempts, snapshot
  ids, decimal percentages, review options, and invalid payloads.
- `test/api_assessment_repository_test.dart` — exact paths, answer payload,
  unsafe-id rejection, and `REVIEW_NOT_AVAILABLE` mapping.
- `test/assessment_run_cubit_test.dart` — load/start, optimistic answer save,
  revert on failure, single submit, immediate expired resume, and timer expiry.

## Backend requirements still outstanding

1. Add the assessment ids to the learning, module, and lecture responses.
2. Implement the attempt-scoped endpoints with idempotent start and submit.
3. Enforce `expires_at` for answer writes as well as grading.
4. Return `question_id` on every snapshot question and numeric option ids.
5. Return `REVIEW_NOT_AVAILABLE` with status `409` when review is forbidden.
6. Decide the authoritative entitlement rule: per-course entitlement or active
   enrollment in the owning level.
7. Update `backend/openapi.yaml`; it currently documents only the legacy scoped
   assessment routes.
