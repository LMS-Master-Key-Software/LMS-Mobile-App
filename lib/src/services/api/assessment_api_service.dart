import 'package:fpdart/fpdart.dart';

import '../../features/assessments/data/models/assessment_models.dart';
import '../../utils/failure.dart';
import '../../utils/typedefs.dart';
import 'api_contract.dart';
import 'backend_api_client.dart';

class AssessmentApiService {
  const AssessmentApiService(this._client);

  final BackendApiClient _client;

  FutureEither<AssessmentDto> getAssessment(String assessmentId) {
    if (!_validId(assessmentId)) return _invalidId('assessment');
    return _client.request(
      'GET',
      ApiContract.assessment(assessmentId),
      decode: AssessmentDto.fromJson,
    );
  }

  FutureEither<AssessmentAttemptDto> startOrResumeAttempt(String assessmentId) {
    if (!_validId(assessmentId)) return _invalidId('assessment');
    return _client.request(
      'POST',
      ApiContract.assessmentAttempts(assessmentId),
      decode: AssessmentAttemptDto.fromJson,
    );
  }

  FutureEither<AssessmentAttemptDto> getAttempt(String attemptId) {
    if (!_validId(attemptId)) return _invalidId('attempt');
    return _client.request(
      'GET',
      ApiContract.attempt(attemptId),
      decode: AssessmentAttemptDto.fromJson,
    );
  }

  FutureEitherVoid saveAnswer({
    required String attemptId,
    required int questionId,
    required List<int> optionIds,
  }) async {
    if (!_validId(attemptId) || questionId < 0) return _invalidId('attempt');
    final SaveAttemptAnswerRequest request;
    try {
      request = SaveAttemptAnswerRequest(selectedOptionIds: optionIds);
    } on ValidationFailure catch (failure) {
      return left(failure);
    }
    return _client.request<void>(
      'PUT',
      ApiContract.attemptAnswer(attemptId, questionId),
      data: request.toJson(),
      decode: (_) {},
    );
  }

  FutureEitherVoid submitAttempt(String attemptId) {
    if (!_validId(attemptId)) return _invalidId('attempt');
    return _client.request<void>(
      'POST',
      ApiContract.attemptSubmit(attemptId),
      decode: (_) {},
    );
  }

  FutureEither<AssessmentResultDto> getResult(String attemptId) {
    if (!_validId(attemptId)) return _invalidId('attempt');
    return _client.request(
      'GET',
      ApiContract.attemptResult(attemptId),
      decode: AssessmentResultDto.fromJson,
    );
  }

  FutureEither<AssessmentReviewDto> getReview(String attemptId) {
    if (!_validId(attemptId)) return _invalidId('attempt');
    return _client.request(
      'GET',
      ApiContract.attemptReview(attemptId),
      decode: AssessmentReviewDto.fromJson,
    );
  }

  static bool _validId(String value) => ApiContract.isValidResourceId(value);

  static FutureEither<T> _invalidId<T>(String resource) async => left(
        ValidationFailure('The $resource identifier is not valid.'),
      );
}
