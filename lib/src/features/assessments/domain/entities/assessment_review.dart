import 'package:equatable/equatable.dart';

import 'assessment.dart';

class AssessmentReviewOption extends Equatable {
  const AssessmentReviewOption({
    required this.id,
    required this.label,
    this.isCorrect = false,
  });

  final int id;
  final String label;
  final bool isCorrect;

  @override
  List<Object?> get props => [id, label, isCorrect];
}

class AssessmentReviewQuestion extends Equatable {
  const AssessmentReviewQuestion({
    required this.questionId,
    required this.prompt,
    required this.options,
    required this.selectedOptionIds,
    required this.correctOptionIds,
    required this.isCorrect,
    this.explanation,
  });

  final int questionId;
  final String prompt;
  final List<AssessmentReviewOption> options;
  final List<int> selectedOptionIds;
  final List<int> correctOptionIds;
  final bool isCorrect;
  final String? explanation;

  @override
  List<Object?> get props => [
        questionId,
        prompt,
        options,
        selectedOptionIds,
        correctOptionIds,
        isCorrect,
        explanation,
      ];
}

class AssessmentReview extends Equatable {
  const AssessmentReview({
    required this.attemptId,
    required this.questions,
    this.reviewPolicy = AssessmentReviewPolicy.unknown,
    this.percentage,
    this.passed,
  });

  final String attemptId;
  final List<AssessmentReviewQuestion> questions;
  final AssessmentReviewPolicy reviewPolicy;
  final double? percentage;
  final bool? passed;

  @override
  List<Object?> get props =>
      [attemptId, questions, reviewPolicy, percentage, passed];
}
