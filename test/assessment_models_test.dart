import 'package:cources/src/features/assessments/data/models/assessment_models.dart';
import 'package:cources/src/features/assessments/domain/entities/assessment.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('assessment DTOs', () {
    test('parses an assessment without treating null attempts as unlimited',
        () {
      final assessment = AssessmentDto.fromJson({
        'data': {
          'id': 9,
          'title': 'Level 1 final',
          'type': 'level_final',
          'review_policy': 'after_pass_or_exhausted',
          'pass_score': '70.00',
          'duration_minutes': 45,
          'attempts_used': 1,
          'attempts_remaining': null,
          'can_start': true,
        },
      }).toEntity();

      expect(assessment.id, '9');
      expect(assessment.type, AssessmentType.levelFinal);
      expect(
        assessment.reviewPolicy,
        AssessmentReviewPolicy.afterPassOrExhausted,
      );
      expect(assessment.attemptsRemaining, isNull);
      expect(assessment.passScore, 70);
      expect(assessment.canStart, isTrue);
    });

    test('parses an attempt snapshot and the server deadline', () {
      final attempt = AssessmentAttemptDto.fromJson({
        'data': {
          'id': 'attempt-1',
          'assessment_id': 9,
          'status': 'in_progress',
          'started_at': '2026-11-09T10:00:00Z',
          'expires_at': '2026-11-09T10:45:00Z',
          'questions': [
            {
              'id': 'snapshot-1',
              'question_id': 77,
              'prompt': 'Which surface faces the tongue?',
              'options': [
                {'id': 101, 'label': 'Lingual'},
                {'id': 102, 'label': 'Buccal'},
              ],
            },
          ],
          'answers': [
            {
              'question_id': 77,
              'selected_option_ids': [101],
            },
          ],
        },
      }).toEntity();

      expect(attempt.id, 'attempt-1');
      expect(attempt.assessmentId, '9');
      expect(attempt.status, AssessmentAttemptStatus.inProgress);
      expect(attempt.answers, {77: 101});
      expect(attempt.questions.single.snapshotId, 'snapshot-1');
      expect(attempt.questions.single.questionId, 77);
      expect(attempt.questions.single.options.first.id, 101);
      expect(attempt.expiresAt, DateTime.utc(2026, 11, 9, 10, 45));
    });

    test('ignores saved answers that are not in the attempt snapshot', () {
      final attempt = AssessmentAttemptDto.fromJson({
        'data': {
          'id': 'attempt-1',
          'assessment_id': 9,
          'status': 'in_progress',
          'questions': [
            {
              'id': 'snapshot-1',
              'question_id': 77,
              'prompt': 'Question',
              'options': [
                {'id': 101, 'label': 'A'},
                {'id': 102, 'label': 'B'},
              ],
            },
          ],
          'answers': [
            {
              'question_id': 999,
              'selected_option_ids': [101],
            },
          ],
        },
      }).toEntity();

      expect(attempt.answers, isEmpty);
    });
    test('uses the snapshot question id only for display, not answers', () {
      final question = AssessmentQuestionDto.fromJson({
        'id': 'snapshot-1',
        'question_id': 77,
        'prompt': 'Question',
        'options': [
          {'id': 101, 'label': 'A'},
          {'id': 102, 'label': 'B'},
        ],
      });

      expect(question.snapshotId, 'snapshot-1');
      expect(question.toEntity().questionId, 77);
    });

    test('parses a decimal percentage string and result metadata', () {
      final result = AssessmentResultDto.fromJson({
        'data': {
          'attempt_id': 44,
          'status': 'graded',
          'passed': true,
          'percentage': '87.50',
          'score': 7,
          'total': 8,
          'pass_score': 70,
          'certificate_id': 'cert-1',
          'review_available': true,
        },
      }).toEntity();

      expect(result.attemptId, '44');
      expect(result.percentage, 87.5);
      expect(result.score, 7);
      expect(result.total, 8);
      expect(result.reviewAvailable, isTrue);
    });

    test('derives percentage only when the server omits it', () {
      final result = AssessmentResultDto.fromJson({
        'attempt_id': 'a',
        'passed': false,
        'score': 1,
        'total': 4,
      }).toEntity();

      expect(result.percentage, 25);
    });

    test('parses review options and locks the policy to the payload', () {
      final review = AssessmentReviewDto.fromJson({
        'data': {
          'attempt_id': 'a',
          'review_policy': 'never',
          'questions': [
            {
              'question_id': 77,
              'prompt': 'Which surface faces the tongue?',
              'selected_option_ids': [101],
              'correct_option_ids': [101],
              'is_correct': true,
              'explanation': 'Lingual faces the tongue.',
              'options': [
                {'id': 101, 'label': 'Lingual', 'is_correct': true},
                {'id': 102, 'label': 'Buccal', 'is_correct': false},
              ],
            },
          ],
        },
      }).toEntity();

      expect(review.reviewPolicy, AssessmentReviewPolicy.never);
      expect(review.questions.single.isCorrect, isTrue);
      expect(review.questions.single.selectedOptionIds, [101]);
      expect(review.questions.single.correctOptionIds, [101]);
      expect(review.questions.single.options.length, 2);
    });

    test('rejects questions without the original question id', () {
      expect(
        () => AssessmentQuestionDto.fromJson({
          'id': 'snapshot-1',
          'prompt': 'Question',
          'options': [
            {'id': 101, 'label': 'A'},
            {'id': 102, 'label': 'B'},
          ],
        }),
        throwsA(isA<ServerFailure>()),
      );
    });

    test('rejects options without a stable id or label', () {
      expect(
        () => AssessmentOptionDto.fromJson({'label': 'No id'}),
        throwsA(isA<ServerFailure>()),
      );
      expect(
        () => AssessmentOptionDto.fromJson({'id': 1}),
        throwsA(isA<ServerFailure>()),
      );
    });
  });
}
