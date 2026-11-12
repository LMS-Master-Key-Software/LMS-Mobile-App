import '../../../../utils/typedefs.dart';
import '../entities/assessment.dart';
import '../entities/assessment_attempt.dart';
import '../entities/assessment_result.dart';
import '../entities/assessment_review.dart';

/// Server-owned candidate assessment lifecycle.
///
/// The client never grades answers and never substitutes demo questions.
abstract interface class AssessmentRepository {
  FutureEither<CandidateAssessment> assessment(String assessmentId);

  /// Idempotently starts a new attempt or resumes the unfinished one.
  FutureEither<AssessmentAttempt> startAttempt(String assessmentId);

  FutureEither<AssessmentAttempt> attempt(String attemptId);

  /// Persists one answer. [questionId] is the original assessment question id,
  /// not the snapshot row id.
  FutureEitherVoid saveAnswer({
    required String attemptId,
    required int questionId,
    required int optionId,
  });

  /// Submission is idempotent; a retry after a timeout is safe.
  FutureEitherVoid submitAttempt(String attemptId);

  FutureEither<AssessmentResult> result(String attemptId);

  FutureEither<AssessmentReview> review(String attemptId);
}
