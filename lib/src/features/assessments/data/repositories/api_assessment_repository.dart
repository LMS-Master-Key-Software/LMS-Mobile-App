import '../../../../services/api/assessment_api_service.dart';
import '../../../../services/api/backend_api_client.dart';
import '../../../../utils/typedefs.dart';
import '../../domain/entities/assessment.dart';
import '../../domain/entities/assessment_attempt.dart';
import '../../domain/entities/assessment_result.dart';
import '../../domain/entities/assessment_review.dart';
import '../../domain/repositories/assessment_repository.dart';

class ApiAssessmentRepository implements AssessmentRepository {
  ApiAssessmentRepository(BackendApiClient client)
      : _service = AssessmentApiService(client);

  final AssessmentApiService _service;

  @override
  FutureEither<CandidateAssessment> assessment(String assessmentId) async {
    final result = await _service.getAssessment(assessmentId);
    return result.map((assessment) => assessment.toEntity());
  }

  @override
  FutureEither<AssessmentAttempt> startAttempt(String assessmentId) async {
    final result = await _service.startOrResumeAttempt(assessmentId);
    return result.map((attempt) => attempt.toEntity());
  }

  @override
  FutureEither<AssessmentAttempt> attempt(String attemptId) async {
    final result = await _service.getAttempt(attemptId);
    return result.map((attempt) => attempt.toEntity());
  }

  @override
  FutureEitherVoid saveAnswer({
    required String attemptId,
    required int questionId,
    required int optionId,
  }) =>
      _service.saveAnswer(
        attemptId: attemptId,
        questionId: questionId,
        optionIds: [optionId],
      );

  @override
  FutureEitherVoid submitAttempt(String attemptId) =>
      _service.submitAttempt(attemptId);

  @override
  FutureEither<AssessmentResult> result(String attemptId) async {
    final result = await _service.getResult(attemptId);
    return result.map((value) => value.toEntity());
  }

  @override
  FutureEither<AssessmentReview> review(String attemptId) async {
    final result = await _service.getReview(attemptId);
    return result.map((review) => review.toEntity());
  }
}
