import 'package:equatable/equatable.dart';

enum AssessmentType {
  lectureQuiz,
  moduleExam,
  levelFinal,
  unknown;

  static AssessmentType parse(String? value) =>
      switch (value?.trim().toLowerCase()) {
        'lecture_quiz' ||
        'lecture-quiz' ||
        'lecturequiz' ||
        'quiz' ||
        'lecture' =>
          AssessmentType.lectureQuiz,
        'module_exam' ||
        'module-exam' ||
        'moduleexam' ||
        'module' =>
          AssessmentType.moduleExam,
        'level_final' ||
        'level-final' ||
        'levelfinal' ||
        'level_final_exam' ||
        'final_exam' ||
        'level' =>
          AssessmentType.levelFinal,
        _ => AssessmentType.unknown,
      };
}

enum AssessmentReviewPolicy {
  afterPassOrExhausted,
  never,
  unknown;

  static AssessmentReviewPolicy parse(String? value) =>
      switch (value?.trim().toLowerCase()) {
        'after_pass_or_exhausted' ||
        'after-pass-or-exhausted' ||
        'afterpassorexhausted' =>
          AssessmentReviewPolicy.afterPassOrExhausted,
        'never' => AssessmentReviewPolicy.never,
        _ => AssessmentReviewPolicy.unknown,
      };
}

enum AssessmentAttemptStatus {
  notStarted,
  inProgress,
  submitted,
  graded,
  expired,
  abandoned,
  unknown;

  static AssessmentAttemptStatus parse(String? value) =>
      switch (value?.trim().toLowerCase()) {
        'not_started' || 'not-started' || 'pending' => notStarted,
        'in_progress' ||
        'in-progress' ||
        'active' ||
        'started' ||
        'resumed' =>
          inProgress,
        'submitted' => submitted,
        'graded' || 'completed' => graded,
        'expired' => expired,
        'abandoned' || 'cancelled' || 'canceled' => abandoned,
        _ => unknown,
      };
}

class CandidateAssessment extends Equatable {
  const CandidateAssessment({
    required this.id,
    required this.title,
    required this.type,
    required this.reviewPolicy,
    this.description,
    this.instructions,
    this.passScore,
    this.durationMinutes,
    this.questionCount,
    this.attemptsAllowed,
    this.attemptsUsed,
    this.attemptsRemaining,
    this.canStart,
    this.unavailableReason,
    this.lastAttemptId,
    this.levelId,
  });

  final String id;
  final String title;
  final AssessmentType type;
  final AssessmentReviewPolicy reviewPolicy;
  final String? description;
  final String? instructions;

  /// Pass mark as a percentage. The server owns grading.
  final double? passScore;

  /// Metadata only. `null` on an attempt means the timer is unlimited.
  final int? durationMinutes;
  final int? questionCount;
  final int? attemptsAllowed;
  final int? attemptsUsed;

  /// `null` does not mean unlimited attempts. It means the server has not
  /// authorised a new attempt; the start endpoint remains authoritative.
  final int? attemptsRemaining;
  final bool? canStart;
  final String? unavailableReason;
  final String? lastAttemptId;

  /// The level this assessment belongs to, when the server says so.
  ///
  /// Used to re-read `GET /v1/levels/{level}/progress` after a passing
  /// attempt. Completion is still decided entirely by the server.
  final String? levelId;

  bool get hasKnownAttemptsRemaining =>
      attemptsRemaining == null || attemptsRemaining! > 0;

  @override
  List<Object?> get props => [
        id,
        title,
        type,
        reviewPolicy,
        description,
        instructions,
        passScore,
        durationMinutes,
        questionCount,
        attemptsAllowed,
        attemptsUsed,
        attemptsRemaining,
        canStart,
        unavailableReason,
        lastAttemptId,
        levelId,
      ];
}
