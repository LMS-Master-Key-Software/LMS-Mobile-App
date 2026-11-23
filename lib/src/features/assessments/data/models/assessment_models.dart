import '../../../../services/api/api_dto.dart';
import '../../../../utils/failure.dart';
import '../../domain/entities/assessment.dart';
import '../../domain/entities/assessment_attempt.dart';
import '../../domain/entities/assessment_result.dart';
import '../../domain/entities/assessment_review.dart';

Map<String, Object?> unwrapAssessment(Object? body, {String? key}) {
  final data = apiData(body);
  final nested = data[key];
  return nested is Map ? apiObject(nested) : data;
}

String requiredAssessmentId(Object? value, String field) {
  if (value is int && value >= 0) return '$value';
  if (value is String && value.trim().isNotEmpty) return value.trim();
  throw ServerFailure('Invalid assessment response: missing $field.');
}

String? optionalAssessmentId(Object? value) {
  if (value is int && value >= 0) return '$value';
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return null;
}

int? optionalIntValue(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

int requiredIntValue(Object? value, String field) {
  final parsed = optionalIntValue(value);
  if (parsed == null) {
    throw ServerFailure('Invalid assessment response: missing $field.');
  }
  return parsed;
}

double? optionalDoubleValue(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

double requiredPercentage(Map<String, Object?> json) {
  final direct = optionalDoubleValue(
    json['percentage'] ?? json['score_percentage'] ?? json['percent'],
  );
  if (direct != null) return direct;
  final score = optionalDoubleValue(json['score'] ?? json['points_earned']);
  final total = optionalDoubleValue(
    json['total'] ?? json['total_points'] ?? json['max_points'],
  );
  if (score != null && total != null && total > 0) {
    return (score / total) * 100;
  }
  throw const ServerFailure(
      'Invalid assessment response: missing result percentage.');
}

bool? optionalBoolValue(Object? value) {
  if (value is bool) return value;
  return null;
}

DateTime? optionalDateValue(Object? value) {
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value.trim());
  }
  return null;
}

class SaveAttemptAnswerRequest {
  SaveAttemptAnswerRequest({required List<int> selectedOptionIds})
      : selectedOptionIds = List<int>.unmodifiable(selectedOptionIds) {
    if (selectedOptionIds.length != 1) {
      throw const ValidationFailure('Select exactly one option.');
    }
    if (selectedOptionIds.single < 0) {
      throw const ValidationFailure('The selected option is not valid.');
    }
  }

  final List<int> selectedOptionIds;

  Map<String, Object?> toJson() => {'selected_option_ids': selectedOptionIds};
}

class AssessmentDto {
  const AssessmentDto({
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
  final double? passScore;
  final int? durationMinutes;
  final int? questionCount;
  final int? attemptsAllowed;
  final int? attemptsUsed;
  final int? attemptsRemaining;
  final bool? canStart;
  final String? unavailableReason;
  final String? lastAttemptId;

  /// The owning level, when the server reports it. Drives the post-pass
  /// completion re-check; never used to decide completion locally.
  final String? levelId;

  factory AssessmentDto.fromJson(Object? body) {
    final json = unwrapAssessment(body, key: 'assessment');
    final title = json['title'];
    if (title is! String || title.trim().isEmpty) {
      throw const ServerFailure(
          'Invalid assessment response: missing assessment title.');
    }
    final eligible = optionalBoolValue(json['eligible']);
    final canStart =
        optionalBoolValue(json['can_start'] ?? json['can_attempt']);
    return AssessmentDto(
      id: requiredAssessmentId(json['id'] ?? json['assessment_id'], 'id'),
      title: title.trim(),
      type: AssessmentType.parse(
          _stringValue(json['type'] ?? json['assessment_type'])),
      reviewPolicy: AssessmentReviewPolicy.parse(
          _stringValue(json['review_policy'] ?? json['answer_review_policy'])),
      description: _stringValue(json['description']),
      instructions: _stringValue(json['instructions'] ?? json['instruction']),
      passScore: optionalDoubleValue(json['pass_score']),
      durationMinutes: optionalIntValue(
          json['duration_minutes'] ?? json['time_limit_minutes']),
      questionCount: optionalIntValue(json['question_count']),
      attemptsAllowed: optionalIntValue(json['attempts_allowed']),
      attemptsUsed: optionalIntValue(json['attempts_used']),
      attemptsRemaining: optionalIntValue(
          json['attempts_remaining'] ?? json['remaining_attempts']),
      canStart: canStart ?? eligible,
      unavailableReason:
          _stringValue(json['unavailable_reason'] ?? json['reason']),
      lastAttemptId: optionalAssessmentId(
          json['last_attempt_id'] ?? json['current_attempt_id']),
      levelId: optionalAssessmentId(json['level_id'] ?? json['level']),
    );
  }

  CandidateAssessment toEntity() => CandidateAssessment(
        id: id,
        title: title,
        type: type,
        reviewPolicy: reviewPolicy,
        description: description,
        instructions: instructions,
        passScore: passScore,
        durationMinutes: durationMinutes,
        questionCount: questionCount,
        attemptsAllowed: attemptsAllowed,
        attemptsUsed: attemptsUsed,
        attemptsRemaining: attemptsRemaining,
        canStart: canStart,
        unavailableReason: unavailableReason,
        lastAttemptId: lastAttemptId,
        levelId: levelId,
      );
}

class AssessmentOptionDto {
  const AssessmentOptionDto({required this.id, required this.label});

  final int id;
  final String label;

  factory AssessmentOptionDto.fromJson(Object? body) {
    final json = apiObject(body);
    final rawId = json['id'] ?? json['option_id'];
    final label = _stringValue(json['label'] ?? json['text'] ?? json['title']);
    if (label == null || label.isEmpty) {
      throw const ServerFailure(
          'Invalid assessment response: missing option label.');
    }
    return AssessmentOptionDto(
      id: requiredIntValue(rawId, 'option id'),
      label: label,
    );
  }

  AssessmentOption toEntity() => AssessmentOption(id: id, label: label);
}

class AssessmentQuestionDto {
  const AssessmentQuestionDto({
    required this.snapshotId,
    required this.questionId,
    required this.prompt,
    required this.options,
  });

  final String snapshotId;
  final int questionId;
  final String prompt;
  final List<AssessmentOptionDto> options;

  factory AssessmentQuestionDto.fromJson(Object? body) {
    final json = apiObject(body);
    final prompt = _stringValue(json['prompt'] ?? json['question']);
    if (prompt == null || prompt.isEmpty) {
      throw const ServerFailure(
          'Invalid assessment response: missing question prompt.');
    }
    final rawOptions = json['options'];
    if (rawOptions is! List || rawOptions.isEmpty) {
      throw const ServerFailure(
          'Invalid assessment response: a question needs options.');
    }
    final options = rawOptions
        .toList(growable: false)
        .asMap()
        .entries
        .map((entry) => AssessmentOptionDto.fromJson(entry.value))
        .toList(growable: false);
    if (options.length < 2) {
      throw const ServerFailure(
          'Invalid assessment response: a question needs at least two options.');
    }
    final snapshotId =
        requiredAssessmentId(json['id'] ?? json['snapshot_id'], 'snapshot id');
    final questionId = requiredIntValue(json['question_id'], 'question_id');
    return AssessmentQuestionDto(
      snapshotId: snapshotId,
      questionId: questionId,
      prompt: prompt,
      options: options,
    );
  }

  AssessmentQuestion toEntity() => AssessmentQuestion(
        snapshotId: snapshotId,
        questionId: questionId,
        prompt: prompt,
        options: options.map((option) => option.toEntity()).toList(),
      );
}

class AssessmentAttemptDto {
  const AssessmentAttemptDto({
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
  final DateTime? expiresAt;
  final int? durationMinutes;
  final Map<int, int> answers;
  final List<AssessmentQuestionDto> questions;

  factory AssessmentAttemptDto.fromJson(Object? body) {
    final json = unwrapAssessment(body, key: 'attempt');
    final rawQuestions = json['questions'];
    if (rawQuestions is! List) {
      throw const ServerFailure(
          'Invalid assessment response: missing attempt questions.');
    }
    final questions = rawQuestions
        .map<AssessmentQuestionDto>(AssessmentQuestionDto.fromJson)
        .toList(growable: false);
    final answers = <int, int>{};
    _readAttemptAnswers(json['answers'], answers);
    for (final question in rawQuestions) {
      if (question is! Map) continue;
      final questionId = optionalIntValue(question['question_id']);
      if (questionId == null) continue;
      final selected = _firstOptionId(question);
      if (selected != null) answers[questionId] = selected;
    }
    final snapshotQuestionIds =
        questions.map((question) => question.questionId).toSet();
    answers.removeWhere(
        (questionId, _) => !snapshotQuestionIds.contains(questionId));
    return AssessmentAttemptDto(
      id: requiredAssessmentId(json['id'] ?? json['attempt_id'], 'attempt id'),
      assessmentId:
          optionalAssessmentId(json['assessment_id'] ?? json['assessment']),
      status: AssessmentAttemptStatus.parse(_stringValue(json['status'])),
      startedAt: optionalDateValue(json['started_at']),
      expiresAt: optionalDateValue(json['expires_at']),
      durationMinutes: optionalIntValue(json['duration_minutes']),
      answers: answers,
      questions: questions,
    );
  }

  AssessmentAttempt toEntity() => AssessmentAttempt(
        id: id,
        assessmentId: assessmentId,
        status: status,
        startedAt: startedAt,
        expiresAt: expiresAt,
        durationMinutes: durationMinutes,
        answers: answers,
        questions: questions
            .map<AssessmentQuestion>((question) => question.toEntity())
            .toList(growable: false),
      );
}

class AssessmentResultDto {
  const AssessmentResultDto({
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
  final double percentage;
  final int? score;
  final int? total;
  final double? passScore;
  final DateTime? submittedAt;
  final String? certificateId;
  final bool? reviewAvailable;

  factory AssessmentResultDto.fromJson(Object? body) {
    final json = unwrapAssessment(body, key: 'result');
    final passed = optionalBoolValue(json['passed'] ?? json['is_passed']);
    if (passed == null) {
      throw const ServerFailure(
          'Invalid assessment response: missing pass decision.');
    }
    return AssessmentResultDto(
      attemptId: requiredAssessmentId(
          json['attempt_id'] ?? json['attemptId'] ?? json['id'], 'attempt_id'),
      assessmentId:
          optionalAssessmentId(json['assessment_id'] ?? json['assessment']),
      status: AssessmentAttemptStatus.parse(_stringValue(json['status'])),
      passed: passed,
      percentage: requiredPercentage(json),
      score: optionalIntValue(json['score'] ?? json['points_earned']),
      total: optionalIntValue(
          json['total'] ?? json['total_points'] ?? json['max_points']),
      passScore: optionalDoubleValue(json['pass_score']),
      submittedAt: optionalDateValue(json['submitted_at']),
      certificateId: optionalAssessmentId(json['certificate_id']),
      reviewAvailable:
          optionalBoolValue(json['review_available'] ?? json['can_review']),
    );
  }

  AssessmentResult toEntity() => AssessmentResult(
        attemptId: attemptId,
        assessmentId: assessmentId,
        status: status,
        passed: passed,
        percentage: percentage,
        score: score,
        total: total,
        passScore: passScore,
        submittedAt: submittedAt,
        certificateId: certificateId,
        reviewAvailable: reviewAvailable,
      );
}

class AssessmentReviewOptionDto {
  const AssessmentReviewOptionDto({
    required this.id,
    required this.label,
    this.isCorrect = false,
  });

  final int id;
  final String label;
  final bool isCorrect;

  factory AssessmentReviewOptionDto.fromJson(Object? body) {
    final json = apiObject(body);
    return AssessmentReviewOptionDto(
      id: requiredIntValue(json['id'] ?? json['option_id'], 'option id'),
      label: _stringValue(json['label'] ?? json['text'] ?? json['title']) ?? '',
      isCorrect:
          optionalBoolValue(json['is_correct'] ?? json['correct']) ?? false,
    );
  }

  AssessmentReviewOption toEntity() =>
      AssessmentReviewOption(id: id, label: label, isCorrect: isCorrect);
}

class AssessmentReviewQuestionDto {
  const AssessmentReviewQuestionDto({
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
  final List<AssessmentReviewOptionDto> options;
  final List<int> selectedOptionIds;
  final List<int> correctOptionIds;
  final bool isCorrect;
  final String? explanation;

  factory AssessmentReviewQuestionDto.fromJson(Object? body) {
    final json = apiObject(body);
    final selected = _optionIds(
        json['selected_option_ids'] ??
            json['selected_option_id'] ??
            json['selected_options'],
        'selected option');
    final correct = _optionIds(
        json['correct_option_ids'] ??
            json['correct_option_id'] ??
            json['correct_options'],
        'correct option');
    final rawOptions = json['options'];
    final options = rawOptions is List
        ? rawOptions
            .map<AssessmentReviewOptionDto>(AssessmentReviewOptionDto.fromJson)
            .toList(growable: false)
        : const <AssessmentReviewOptionDto>[];
    final isCorrect =
        optionalBoolValue(json['is_correct'] ?? json['correct']) ??
            (selected.isNotEmpty &&
                correct.isNotEmpty &&
                selected.any(correct.contains));
    return AssessmentReviewQuestionDto(
      questionId:
          requiredIntValue(json['question_id'] ?? json['id'], 'question_id'),
      prompt: _stringValue(json['prompt'] ?? json['question']) ?? '',
      options: options,
      selectedOptionIds: selected,
      correctOptionIds: correct,
      isCorrect: isCorrect,
      explanation: _stringValue(json['explanation']),
    );
  }

  AssessmentReviewQuestion toEntity() => AssessmentReviewQuestion(
        questionId: questionId,
        prompt: prompt,
        options: options.map((option) => option.toEntity()).toList(),
        selectedOptionIds: selectedOptionIds,
        correctOptionIds: correctOptionIds,
        isCorrect: isCorrect,
        explanation: explanation,
      );
}

class AssessmentReviewDto {
  const AssessmentReviewDto({
    required this.attemptId,
    required this.questions,
    this.reviewPolicy = AssessmentReviewPolicy.unknown,
    this.percentage,
    this.passed,
  });

  final String attemptId;
  final List<AssessmentReviewQuestionDto> questions;
  final AssessmentReviewPolicy reviewPolicy;
  final double? percentage;
  final bool? passed;

  factory AssessmentReviewDto.fromJson(Object? body) {
    final json = unwrapAssessment(body, key: 'review');
    final rawQuestions =
        json['questions'] ?? json['review_questions'] ?? json['answers'];
    if (rawQuestions is! List) {
      throw const ServerFailure(
          'Invalid assessment response: missing review questions.');
    }
    return AssessmentReviewDto(
      attemptId: requiredAssessmentId(
          json['attempt_id'] ?? json['attemptId'] ?? json['id'], 'attempt_id'),
      reviewPolicy: AssessmentReviewPolicy.parse(
          _stringValue(json['review_policy'] ?? json['answer_review_policy'])),
      percentage:
          optionalDoubleValue(json['percentage'] ?? json['score_percentage']),
      passed: optionalBoolValue(json['passed']),
      questions: rawQuestions
          .map<AssessmentReviewQuestionDto>(
              AssessmentReviewQuestionDto.fromJson)
          .toList(growable: false),
    );
  }

  AssessmentReview toEntity() => AssessmentReview(
        attemptId: attemptId,
        reviewPolicy: reviewPolicy,
        percentage: percentage,
        passed: passed,
        questions: questions
            .map<AssessmentReviewQuestion>((question) => question.toEntity())
            .toList(growable: false),
      );
}

String? _stringValue(Object? value) {
  if (value is String && value.trim().isNotEmpty) return value.trim();
  return null;
}

void _readAttemptAnswers(Object? raw, Map<int, int> target) {
  if (raw is Map) {
    for (final entry in raw.entries) {
      final questionId = optionalIntValue(entry.key);
      final optionId = _firstOptionId(entry.value);
      if (questionId != null && optionId != null) {
        target[questionId] = optionId;
      }
    }
    return;
  }
  if (raw is List) {
    for (final item in raw) {
      if (item is! Map) continue;
      final questionId = optionalIntValue(item['question_id']);
      final optionId = _firstOptionId(item);
      if (questionId != null && optionId != null) {
        target[questionId] = optionId;
      }
    }
  }
}

int? _firstOptionId(Object? value) {
  if (value is Map) {
    return _firstOptionId(value['selected_option_ids'] ??
        value['selected_option_id'] ??
        value['selected_options'] ??
        value['option_id'] ??
        value['option_ids']);
  }
  if (value is List) {
    for (final item in value) {
      final id = _firstOptionId(item);
      if (id != null) return id;
    }
    return null;
  }
  return optionalIntValue(value);
}

List<int> _optionIds(Object? value, String field) {
  if (value == null) return const [];
  if (value is List) {
    return value
        .map((item) {
          if (item is Map) {
            return optionalIntValue(item['id'] ?? item['option_id']);
          }
          return optionalIntValue(item);
        })
        .whereType<int>()
        .toList(growable: false);
  }
  if (value is Map) {
    final id = optionalIntValue(
        value['id'] ?? value['option_id'] ?? value['selected_option_id']);
    return id == null ? const [] : [id];
  }
  final id = optionalIntValue(value);
  if (id == null) {
    throw ServerFailure('Invalid assessment response: invalid $field id.');
  }
  return [id];
}
