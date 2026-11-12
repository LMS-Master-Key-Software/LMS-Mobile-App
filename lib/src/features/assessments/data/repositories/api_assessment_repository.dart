import 'package:fpdart/fpdart.dart';

import '../../../../services/api/api_contract.dart';
import '../../../../services/api/backend_api_client.dart';
import '../../../../utils/failure.dart';
import '../../../../utils/typedefs.dart';
import '../../domain/entities/assessment.dart';
import '../../domain/entities/assessment_attempt.dart';
import '../../domain/entities/assessment_result.dart';
import '../../domain/entities/assessment_review.dart';
import '../../domain/repositories/assessment_repository.dart';
import '../models/assessment_models.dart';

class ApiAssessmentRepository implements AssessmentRepository {
  const ApiAssessmentRepository(this._client);

  final BackendApiClient _client;

  @override
  FutureEither<CandidateAssessment> assessment(String assessmentId) {
    if (!_validId(assessmentId)) return _invalidId();
    return _client.request(
      'GET',
      ApiContract.assessment(assessmentId),
      decode: (body) => AssessmentDto.fromJson(body).toEntity(),
    );
  }

  @override
  FutureEither<AssessmentAttempt> startAttempt(String assessmentId) {
    if (!_validId(assessmentId)) return _invalidId();
    return _client.request(
      'POST',
      ApiContract.assessmentAttempts(assessmentId),
      decode: (body) => AssessmentAttemptDto.fromJson(body).toEntity(),
    );
  }

  @override
  FutureEither<AssessmentAttempt> attempt(String attemptId) {
    if (!_validId(attemptId)) return _invalidId();
    return _client.request(
      'GET',
      ApiContract.attempt(attemptId),
      decode: (body) => AssessmentAttemptDto.fromJson(body).toEntity(),
    );
  }

  @override
  FutureEitherVoid saveAnswer({
    required String attemptId,
    required int questionId,
    required int optionId,
  }) {
    if (!_validId(attemptId) || questionId < 0 || optionId < 0) {
      return _invalidId();
    }
    return _client.request<void>(
      'PUT',
      ApiContract.attemptAnswer(attemptId, questionId),
      data: {
        'selected_option_ids': [optionId],
      },
      decode: (_) {},
    );
  }

  @override
  FutureEitherVoid submitAttempt(String attemptId) {
    if (!_validId(attemptId)) return _invalidId();
    return _client.request<void>(
      'POST',
      ApiContract.attemptSubmit(attemptId),
      decode: (_) {},
    );
  }

  @override
  FutureEither<AssessmentResult> result(String attemptId) {
    if (!_validId(attemptId)) return _invalidId();
    return _client.request(
      'GET',
      ApiContract.attemptResult(attemptId),
      decode: (body) => AssessmentResultDto.fromJson(body).toEntity(),
    );
  }

  @override
  FutureEither<AssessmentReview> review(String attemptId) {
    if (!_validId(attemptId)) return _invalidId();
    return _client.request(
      'GET',
      ApiContract.attemptReview(attemptId),
      decode: (body) => AssessmentReviewDto.fromJson(body).toEntity(),
    );
  }

  static bool _validId(String value) => ApiContract.isValidResourceId(value);

  static FutureEither<T> _invalidId<T>() async => left(
        const ValidationFailure('The assessment identifier is not valid.'),
      );
}
