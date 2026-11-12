import '../../../../utils/async_state.dart';
import '../../../../utils/failure.dart';
import '../../domain/entities/assessment.dart';
import '../../domain/entities/assessment_attempt.dart';

class AssessmentRunState {
  const AssessmentRunState({
    this.assessment = const RequestInitial<CandidateAssessment>(),
    this.attempt = const RequestInitial<AssessmentAttempt>(),
    this.answers = const {},
    this.savingQuestionIds = const {},
    this.starting = false,
    this.submitting = false,
    this.expired = false,
    this.submittedAttemptId,
    this.actionFailure,
  });

  final RequestState<CandidateAssessment> assessment;
  final RequestState<AssessmentAttempt> attempt;

  /// Original question id -> selected option id.
  final Map<int, int> answers;
  final Set<int> savingQuestionIds;
  final bool starting;
  final bool submitting;
  final bool expired;
  final String? submittedAttemptId;
  final Failure? actionFailure;

  CandidateAssessment? get assessmentData => switch (assessment) {
        RequestSuccess(:final data) => data,
        _ => null,
      };

  AssessmentAttempt? get attemptData => switch (attempt) {
        RequestSuccess(:final data) => data,
        _ => null,
      };

  bool get isBusy => starting || submitting;

  bool get allQuestionsAnswered {
    final current = attemptData;
    if (current == null || current.questions.isEmpty) return false;
    return current.questions
        .every((question) => answers.containsKey(question.questionId));
  }

  int get answeredCount {
    final current = attemptData;
    if (current == null) return 0;
    return current.questions
        .where((question) => answers.containsKey(question.questionId))
        .length;
  }

  AssessmentRunState copyWith({
    RequestState<CandidateAssessment>? assessment,
    RequestState<AssessmentAttempt>? attempt,
    Map<int, int>? answers,
    Set<int>? savingQuestionIds,
    bool? starting,
    bool? submitting,
    bool? expired,
    String? submittedAttemptId,
    Failure? actionFailure,
    bool clearActionFailure = false,
  }) =>
      AssessmentRunState(
        assessment: assessment ?? this.assessment,
        attempt: attempt ?? this.attempt,
        answers: answers ?? this.answers,
        savingQuestionIds: savingQuestionIds ?? this.savingQuestionIds,
        starting: starting ?? this.starting,
        submitting: submitting ?? this.submitting,
        expired: expired ?? this.expired,
        submittedAttemptId: submittedAttemptId ?? this.submittedAttemptId,
        actionFailure:
            clearActionFailure ? null : actionFailure ?? this.actionFailure,
      );
}
