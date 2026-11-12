import '../../../../utils/typedefs.dart';
import '../entities/assessment.dart';
import '../entities/assessment_attempt.dart';
import '../entities/assessment_result.dart';
import '../entities/assessment_review.dart';
import '../repositories/assessment_repository.dart';

class GetAssessment {
  const GetAssessment(this._repository);

  final AssessmentRepository _repository;

  FutureEither<CandidateAssessment> call(String assessmentId) =>
      _repository.assessment(assessmentId);
}

class StartAssessmentAttempt {
  const StartAssessmentAttempt(this._repository);

  final AssessmentRepository _repository;

  FutureEither<AssessmentAttempt> call(String assessmentId) =>
      _repository.startAttempt(assessmentId);
}

class GetAssessmentAttempt {
  const GetAssessmentAttempt(this._repository);

  final AssessmentRepository _repository;

  FutureEither<AssessmentAttempt> call(String attemptId) =>
      _repository.attempt(attemptId);
}

class SaveAssessmentAnswer {
  const SaveAssessmentAnswer(this._repository);

  final AssessmentRepository _repository;

  FutureEitherVoid call({
    required String attemptId,
    required int questionId,
    required int optionId,
  }) =>
      _repository.saveAnswer(
        attemptId: attemptId,
        questionId: questionId,
        optionId: optionId,
      );
}

class SubmitAssessmentAttempt {
  const SubmitAssessmentAttempt(this._repository);

  final AssessmentRepository _repository;

  FutureEitherVoid call(String attemptId) =>
      _repository.submitAttempt(attemptId);
}

class GetAssessmentResult {
  const GetAssessmentResult(this._repository);

  final AssessmentRepository _repository;

  FutureEither<AssessmentResult> call(String attemptId) =>
      _repository.result(attemptId);
}

class GetAssessmentReview {
  const GetAssessmentReview(this._repository);

  final AssessmentRepository _repository;

  FutureEither<AssessmentReview> call(String attemptId) =>
      _repository.review(attemptId);
}
