import 'package:equatable/equatable.dart';

import 'assessment.dart';

class AssessmentOption extends Equatable {
  const AssessmentOption({required this.id, required this.label});

  final int id;
  final String label;

  @override
  List<Object?> get props => [id, label];
}

class AssessmentQuestion extends Equatable {
  const AssessmentQuestion({
    required this.snapshotId,
    required this.questionId,
    required this.prompt,
    required this.options,
  });

  /// Identifier of this question inside the attempt snapshot.
  final String snapshotId;

  /// Original assessment-bank identifier. Answer requests must use this value.
  final int questionId;
  final String prompt;
  final List<AssessmentOption> options;

  @override
  List<Object?> get props => [snapshotId, questionId, prompt, options];
}

class AssessmentAttempt extends Equatable {
  const AssessmentAttempt({
    required this.id,
    required this.status,
    required this.questions,
    this.assessmentId,
    this.startedAt,
    this.expiresAt,
    this.durationMinutes,
    this.answers = const {},
  });

  final String id;
  final String? assessmentId;
  final AssessmentAttemptStatus status;
  final DateTime? startedAt;

  /// Server-authoritative deadline. `null` means the attempt is untimed.
  final DateTime? expiresAt;
  final int? durationMinutes;

  /// Original question id -> selected option id.
  final Map<int, int> answers;
  final List<AssessmentQuestion> questions;

  bool get isSubmitted =>
      status == AssessmentAttemptStatus.submitted ||
      status == AssessmentAttemptStatus.graded ||
      status == AssessmentAttemptStatus.expired;

  bool isExpiredAt(DateTime now) =>
      expiresAt != null && !now.isBefore(expiresAt!);

  Duration? remainingAt(DateTime now) {
    final deadline = expiresAt;
    if (deadline == null) return null;
    final remaining = deadline.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  AssessmentAttempt copyWith({
    AssessmentAttemptStatus? status,
    Map<int, int>? answers,
  }) =>
      AssessmentAttempt(
        id: id,
        assessmentId: assessmentId,
        status: status ?? this.status,
        startedAt: startedAt,
        expiresAt: expiresAt,
        durationMinutes: durationMinutes,
        answers: answers ?? this.answers,
        questions: questions,
      );

  @override
  List<Object?> get props => [
        id,
        assessmentId,
        status,
        startedAt,
        expiresAt,
        durationMinutes,
        answers,
        questions,
      ];
}
