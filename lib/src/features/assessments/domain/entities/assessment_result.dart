import 'package:equatable/equatable.dart';

import 'assessment.dart';

class AssessmentResult extends Equatable {
  const AssessmentResult({
    required this.attemptId,
    required this.passed,
    required this.percentage,
    this.assessmentId,
    this.status = AssessmentAttemptStatus.graded,
    this.score,
    this.total,
    this.passScore,
    this.submittedAt,
    this.certificateId,
    this.reviewAvailable,
  });

  final String attemptId;
  final String? assessmentId;
  final AssessmentAttemptStatus status;
  final bool passed;

  /// Server-computed percentage. The API sends this as a decimal string.
  final double percentage;
  final int? score;
  final int? total;
  final double? passScore;
  final DateTime? submittedAt;
  final String? certificateId;

  /// `null` means the result did not state availability; the review endpoint
  /// remains authoritative and may still return 409.
  final bool? reviewAvailable;

  @override
  List<Object?> get props => [
        attemptId,
        assessmentId,
        status,
        passed,
        percentage,
        score,
        total,
        passScore,
        submittedAt,
        certificateId,
        reviewAvailable,
      ];
}
