import 'package:cources/src/features/assessments/domain/entities/assessment.dart';
import 'package:cources/src/features/assessments/domain/entities/assessment_attempt.dart';
import 'package:cources/src/features/assessments/domain/entities/assessment_result.dart';
import 'package:cources/src/features/assessments/domain/entities/assessment_review.dart';
import 'package:cources/src/features/assessments/domain/repositories/assessment_repository.dart';
import 'package:cources/src/features/assessments/domain/usecases/assessment_usecases.dart';
import 'package:cources/src/features/assessments/presentation/bloc/assessment_run_cubit.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

class _FakeRepository implements AssessmentRepository {
  _FakeRepository({this.saveFailure, this.assessmentOverride, this.attemptOverride});

  final Failure? saveFailure;
  final CandidateAssessment? assessmentOverride;

  /// What `GET /v1/attempts/{attempt}` answers, when it should differ from
  /// the attempt `POST .../attempts` handed back.
  final AssessmentAttempt? attemptOverride;

  int attemptReads = 0;
  int saveCalls = 0;
  int startCalls = 0;
  int submitCalls = 0;

  static const assessmentFixture = CandidateAssessment(
    id: '9',
    title: 'Final',
    type: AssessmentType.levelFinal,
    reviewPolicy: AssessmentReviewPolicy.afterPassOrExhausted,
    canStart: true,
    attemptsRemaining: 2,
  );

  static final attemptFixture = AssessmentAttempt(
    id: '55',
    assessmentId: '9',
    status: AssessmentAttemptStatus.inProgress,
    startedAt: DateTime.utc(2026, 11, 9, 10),
    expiresAt: DateTime.utc(2026, 11, 9, 10, 45),
    questions: const [
      AssessmentQuestion(
        snapshotId: 's1',
        questionId: 77,
        prompt: 'Choose one',
        options: [
          AssessmentOption(id: 1, label: 'A'),
          AssessmentOption(id: 2, label: 'B'),
        ],
      ),
      AssessmentQuestion(
        snapshotId: 's2',
        questionId: 78,
        prompt: 'Choose another',
        options: [
          AssessmentOption(id: 3, label: 'C'),
          AssessmentOption(id: 4, label: 'D'),
        ],
      ),
    ],
  );

  @override
  FutureEither<CandidateAssessment> assessment(String assessmentId) async =>
      right(assessmentOverride ?? assessmentFixture);

  @override
  FutureEither<AssessmentAttempt> startAttempt(String assessmentId) async {
    startCalls++;
    return right(attemptFixture);
  }

  @override
  FutureEither<AssessmentAttempt> attempt(String attemptId) async {
    attemptReads++;
    return right(attemptOverride ?? attemptFixture);
  }

  @override
  FutureEitherVoid saveAnswer({
    required String attemptId,
    required int questionId,
    required int optionId,
  }) async {
    saveCalls++;
    return saveFailure == null ? right(null) : left(saveFailure!);
  }

  @override
  FutureEitherVoid submitAttempt(String attemptId) async {
    submitCalls++;
    return right(null);
  }

  @override
  FutureEither<AssessmentResult> result(String attemptId) async => right(
        const AssessmentResult(
          attemptId: '55',
          passed: true,
          percentage: 100,
        ),
      );

  @override
  FutureEither<AssessmentReview> review(String attemptId) async => right(
        const AssessmentReview(attemptId: '55', questions: []),
      );
}

AssessmentRunCubit _cubit(
  _FakeRepository repository, {
  DateTime Function()? clock,
}) =>
    AssessmentRunCubit(
      assessmentId: '9',
      getAssessment: GetAssessment(repository),
      startAttempt: StartAssessmentAttempt(repository),
      getAttempt: GetAssessmentAttempt(repository),
      saveAnswer: SaveAssessmentAnswer(repository),
      submitAttempt: SubmitAssessmentAttempt(repository),
      now: clock ?? () => DateTime.utc(2026, 11, 9, 10, 5),
    );

void main() {
  test('loads the assessment and starts the idempotent attempt', () async {
    final cubit = _cubit(_FakeRepository());
    await cubit.load();
    expect(cubit.state.assessmentData?.title, 'Final');
    await cubit.start();
    expect(cubit.state.attemptData?.id, '55');
    expect(cubit.state.answers, isEmpty);
    await cubit.close();
  });

  test('saves an answer and tracks the saving state', () async {
    final repository = _FakeRepository();
    final cubit = _cubit(repository);
    await cubit.load();
    await cubit.start();
    final question = cubit.state.attemptData!.questions.first;

    cubit.selectOption(question: question, optionId: 2);
    expect(cubit.state.answers[77], 2);
    expect(cubit.state.savingQuestionIds, contains(77));
    await Future<void>.delayed(Duration.zero);

    expect(repository.saveCalls, 1);
    expect(cubit.state.savingQuestionIds, isEmpty);
    expect(cubit.state.answers[77], 2);
    await cubit.close();
  });

  test('reverts an answer when persistence fails', () async {
    final repository = _FakeRepository(
      saveFailure: const NetworkFailure('Offline'),
    );
    final cubit = _cubit(repository);
    await cubit.load();
    await cubit.start();
    final question = cubit.state.attemptData!.questions.first;

    cubit.selectOption(question: question, optionId: 2);
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.answers[77], isNull);
    expect(cubit.state.actionFailure, isA<NetworkFailure>());
    await cubit.close();
  });

  test('does not start when the server has not authorized the attempt',
      () async {
    final repository = _FakeRepository(
      assessmentOverride: const CandidateAssessment(
        id: '9',
        title: 'Final',
        type: AssessmentType.levelFinal,
        reviewPolicy: AssessmentReviewPolicy.afterPassOrExhausted,
        canStart: false,
      ),
    );
    final cubit = _cubit(repository);
    await cubit.load();
    expect(await cubit.start(), isFalse);
    expect(repository.startCalls, 0);
    await cubit.close();
  });

  test('submits once and exposes the attempt id for result navigation',
      () async {
    final repository = _FakeRepository();
    final cubit = _cubit(repository);
    await cubit.load();
    await cubit.start();
    cubit.selectOption(
      question: cubit.state.attemptData!.questions.first,
      optionId: 1,
    );
    await Future<void>.delayed(Duration.zero);

    final submitted = await cubit.submit();
    expect(submitted, isTrue);
    expect(repository.submitCalls, 1);
    expect(cubit.state.submittedAttemptId, '55');
    expect(cubit.state.attemptData?.status, AssessmentAttemptStatus.submitted);
    await cubit.close();
  });

  test('submits immediately when a resumed attempt is already expired',
      () async {
    final repository = _FakeRepository();
    final cubit = _cubit(
      repository,
      clock: () => DateTime.utc(2026, 11, 9, 10, 46),
    );
    await cubit.load();
    await cubit.start();
    await Future<void>.delayed(Duration.zero);

    expect(cubit.state.expired, isTrue);
    expect(repository.submitCalls, 1);
    expect(cubit.state.submittedAttemptId, '55');
    await cubit.close();
  });

  test('uses the server deadline to auto-submit after expiry', () async {
    var now = DateTime.utc(2026, 11, 9, 10, 5);
    final repository = _FakeRepository();
    final cubit = _cubit(repository, clock: () => now);
    await cubit.load();
    await cubit.start();
    expect(repository.submitCalls, 0);

    now = DateTime.utc(2026, 11, 9, 10, 46);
    final submitted = await cubit.checkExpiry();
    expect(submitted, isTrue);
    expect(repository.submitCalls, 1);
    expect(cubit.state.submittedAttemptId, '55');
    await cubit.close();
  });

  test('expiry is decided by the server, not the local clock', () async {
    var now = DateTime.utc(2026, 11, 9, 10, 5);
    final repository = _FakeRepository();
    final cubit = _cubit(repository, clock: () => now);
    await cubit.load();
    await cubit.start();
    expect(repository.attemptReads, 0);

    now = DateTime.utc(2026, 11, 9, 10, 46);
    await cubit.checkExpiry();

    // Returning to the foreground re-reads GET /v1/attempts/{attempt} before
    // acting: the countdown is only a UX aid.
    expect(repository.attemptReads, 1);
    await cubit.close();
  });

  test('an attempt the server already closed is not submitted again',
      () async {
    var now = DateTime.utc(2026, 11, 9, 10, 5);
    final repository = _FakeRepository(
      attemptOverride: AssessmentAttempt(
        id: '55',
        assessmentId: '9',
        status: AssessmentAttemptStatus.submitted,
        startedAt: DateTime.utc(2026, 11, 9, 10),
        expiresAt: DateTime.utc(2026, 11, 9, 10, 45),
        questions: _FakeRepository.attemptFixture.questions,
      ),
    );
    final cubit = _cubit(repository, clock: () => now);
    await cubit.load();
    await cubit.start();

    // The window closed while the app was backgrounded and the server
    // submitted the attempt itself.
    now = DateTime.utc(2026, 11, 9, 10, 46);
    final submitted = await cubit.checkExpiry();

    expect(submitted, isFalse);
    expect(repository.submitCalls, 0);
    expect(cubit.state.submittedAttemptId, '55');
    await cubit.close();
  });

  test('does not auto-submit twice', () async {
    var now = DateTime.utc(2026, 11, 9, 10, 5);
    final repository = _FakeRepository();
    final cubit = _cubit(repository, clock: () => now);
    await cubit.load();
    await cubit.start();

    now = DateTime.utc(2026, 11, 9, 10, 46);
    await cubit.checkExpiry();
    await cubit.checkExpiry();
    expect(repository.submitCalls, 1);
    await cubit.close();
  });
}
