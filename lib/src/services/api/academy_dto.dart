import '../../utils/failure.dart';
import 'api_dto.dart';

/// Parsing helpers shared by the academy DTOs.
///
/// Parsing is deliberately defensive: unknown enum members degrade to a safe
/// default instead of throwing, and optional fields accept `null`. Only a
/// missing or mistyped *required* field is an error, because that means the
/// server broke the contract.
String requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw ServerFailure('Invalid response: "$key" must be a non-empty string.');
  }
  return value;
}

String? optionalString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is String) return value.isEmpty ? null : value;
  return value.toString();
}

bool requiredBool(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! bool) {
    throw ServerFailure('Invalid response: "$key" must be a boolean.');
  }
  return value;
}

bool optionalBool(Map<String, Object?> json, String key,
    {bool fallback = false}) {
  final value = json[key];
  return value is bool ? value : fallback;
}

int requiredInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw ServerFailure('Invalid response: "$key" must be an integer.');
}

int? optionalInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is String) return int.tryParse(value);
  return null;
}

double? optionalDouble(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

DateTime? optionalDate(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value);
}

List<Map<String, Object?>> objectList(Object? value, String key) {
  if (value == null) return const [];
  if (value is! List) {
    throw ServerFailure('Invalid response: "$key" must be a list.');
  }
  return value.map(apiObject).toList(growable: false);
}

// ───────────────────────────── Account & profile ─────────────────────────────

/// Flags that drive the first-login flow.
class AccountFlagsDto {
  const AccountFlagsDto({
    required this.isNewlyRegistered,
    required this.passwordChangeRequired,
    required this.profileComplete,
    this.passwordChangedAt,
  });

  final bool isNewlyRegistered;
  final bool passwordChangeRequired;
  final bool profileComplete;
  final DateTime? passwordChangedAt;

  factory AccountFlagsDto.fromJson(Object? body) {
    final json = apiObject(body);
    return AccountFlagsDto(
      isNewlyRegistered: requiredBool(json, 'is_newly_registered'),
      passwordChangeRequired: requiredBool(json, 'password_change_required'),
      profileComplete: optionalBool(json, 'profile_complete'),
      passwordChangedAt: optionalDate(json, 'password_changed_at'),
    );
  }
}

/// Candidate profile. `email` is immutable and is never sent back on update.
class CandidateProfileDto {
  const CandidateProfileDto({
    required this.id,
    required this.name,
    required this.email,
    required this.profileComplete,
    this.phone,
    this.address,
    this.country,
    this.city,
    this.education,
    this.photoUrl,
    this.assignedLevelId,
  });

  final String id;
  final String name;
  final String email;
  final bool profileComplete;
  final String? phone;
  final String? address;
  final String? country;
  final String? city;
  final String? education;
  final String? photoUrl;
  final String? assignedLevelId;

  factory CandidateProfileDto.fromJson(Object? body) {
    final json = apiObject(body);
    return CandidateProfileDto(
      id: requiredString(json, 'id'),
      name: requiredString(json, 'name'),
      email: requiredString(json, 'email'),
      profileComplete: optionalBool(json, 'profile_complete'),
      phone: optionalString(json, 'phone'),
      address: optionalString(json, 'address'),
      country: optionalString(json, 'country'),
      city: optionalString(json, 'city'),
      education: optionalString(json, 'education'),
      photoUrl: optionalString(json, 'photo_url'),
      assignedLevelId: optionalString(json, 'assigned_level_id'),
    );
  }

  /// Update payload. `email` is intentionally absent — it cannot be changed.
  Map<String, Object?> toUpdateJson() => {
        'name': name,
        'phone': phone,
        'address': address,
        'country': country,
        'city': city,
        'education': education,
      };

  CandidateProfileDto copyWith({
    String? name,
    String? phone,
    String? address,
    String? country,
    String? city,
    String? education,
  }) =>
      CandidateProfileDto(
        id: id,
        name: name ?? this.name,
        email: email,
        profileComplete: profileComplete,
        phone: phone ?? this.phone,
        address: address ?? this.address,
        country: country ?? this.country,
        city: city ?? this.city,
        education: education ?? this.education,
        photoUrl: photoUrl,
        assignedLevelId: assignedLevelId,
      );
}

// ───────────────────────────── Learning tree ─────────────────────────────

/// Why an item is not available. Unknown values degrade to [LockReason.unknown]
/// so a new server-side reason never blanks the screen.
enum LockReason {
  none,
  notEntitled,
  levelNotReached,
  previousIncomplete,
  expired,
  unknown;

  static LockReason parse(String? value) => switch (value) {
        null || '' || 'none' => LockReason.none,
        'not_entitled' => LockReason.notEntitled,
        'level_not_reached' => LockReason.levelNotReached,
        'previous_incomplete' => LockReason.previousIncomplete,
        'expired' => LockReason.expired,
        _ => LockReason.unknown,
      };
}

class LevelDto {
  const LevelDto({
    required this.id,
    required this.number,
    required this.title,
    required this.locked,
    required this.lockReason,
    required this.modules,
    this.description,
    this.completedModules = 0,
    this.totalModules = 0,
    this.hasFinalExam = false,
    this.finalExamAssessmentId,
  });

  final String id;
  final int number;
  final String title;
  final bool locked;
  final LockReason lockReason;
  final List<ModuleDto> modules;
  final String? description;
  final int completedModules;
  final int totalModules;
  final bool hasFinalExam;
  final String? finalExamAssessmentId;

  factory LevelDto.fromJson(Object? body) {
    final json = apiObject(body);
    return LevelDto(
      id: requiredString(json, 'id'),
      number: requiredInt(json, 'number'),
      title: requiredString(json, 'title'),
      locked: optionalBool(json, 'locked'),
      lockReason: LockReason.parse(optionalString(json, 'lock_reason')),
      modules: objectList(json['modules'], 'modules')
          .map<ModuleDto>(ModuleDto.fromJson)
          .toList(growable: false),
      description: optionalString(json, 'description'),
      completedModules: optionalInt(json, 'completed_modules') ?? 0,
      totalModules: optionalInt(json, 'total_modules') ?? 0,
      hasFinalExam: optionalBool(json, 'has_final_exam'),
      finalExamAssessmentId: optionalString(json, 'final_exam_assessment_id') ??
          optionalString(json, 'assessment_id'),
    );
  }
}

class ModuleDto {
  const ModuleDto({
    required this.id,
    required this.title,
    required this.locked,
    required this.lockReason,
    required this.lectures,
    this.description,
    this.completedLectures = 0,
    this.totalLectures = 0,
    this.hasExam = false,
    this.examAssessmentId,
  });

  final String id;
  final String title;
  final bool locked;
  final LockReason lockReason;
  final List<LectureSummaryDto> lectures;
  final String? description;
  final int completedLectures;
  final int totalLectures;
  final bool hasExam;
  final String? examAssessmentId;

  factory ModuleDto.fromJson(Object? body) {
    final json = apiObject(body);
    return ModuleDto(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      locked: optionalBool(json, 'locked'),
      lockReason: LockReason.parse(optionalString(json, 'lock_reason')),
      lectures: objectList(json['lectures'], 'lectures')
          .map<LectureSummaryDto>(LectureSummaryDto.fromJson)
          .toList(growable: false),
      description: optionalString(json, 'description'),
      completedLectures: optionalInt(json, 'completed_lectures') ?? 0,
      totalLectures: optionalInt(json, 'total_lectures') ?? 0,
      hasExam: optionalBool(json, 'has_exam'),
      examAssessmentId: optionalString(json, 'exam_assessment_id') ??
          optionalString(json, 'assessment_id'),
    );
  }
}

class LectureSummaryDto {
  const LectureSummaryDto({
    required this.id,
    required this.title,
    required this.locked,
    required this.lockReason,
    required this.completed,
    this.durationSeconds = 0,
    this.hasVideo = true,
    this.hasQuiz = false,
    this.attachmentsCount = 0,
    this.quizAssessmentId,
  });

  final String id;
  final String title;
  final bool locked;
  final LockReason lockReason;
  final bool completed;
  final int durationSeconds;
  final bool hasVideo;
  final bool hasQuiz;
  final int attachmentsCount;
  final String? quizAssessmentId;

  factory LectureSummaryDto.fromJson(Object? body) {
    final json = apiObject(body);
    return LectureSummaryDto(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      locked: optionalBool(json, 'locked'),
      lockReason: LockReason.parse(optionalString(json, 'lock_reason')),
      completed: optionalBool(json, 'completed'),
      durationSeconds: optionalInt(json, 'duration_seconds') ?? 0,
      hasVideo: optionalBool(json, 'has_video', fallback: true),
      hasQuiz: optionalBool(json, 'has_quiz'),
      attachmentsCount: optionalInt(json, 'attachments_count') ?? 0,
      quizAssessmentId: optionalString(json, 'quiz_assessment_id') ??
          optionalString(json, 'assessment_id'),
    );
  }
}

// ───────────────────────────── Attachments ─────────────────────────────

class LectureAttachmentDto {
  const LectureAttachmentDto({
    required this.id,
    required this.title,
    required this.mimeType,
    this.sizeBytes,
    this.pageCount,
    this.downloadable = false,
  });

  final String id;
  final String title;
  final String mimeType;
  final int? sizeBytes;
  final int? pageCount;
  final bool downloadable;

  bool get isPdf => mimeType == 'application/pdf';

  factory LectureAttachmentDto.fromJson(Object? body) {
    final json = apiObject(body);
    return LectureAttachmentDto(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      mimeType: optionalString(json, 'mime_type') ?? 'application/pdf',
      sizeBytes: optionalInt(json, 'size_bytes'),
      pageCount: optionalInt(json, 'page_count'),
      downloadable: optionalBool(json, 'downloadable'),
    );
  }
}

/// Short-lived signed URL for viewing one attachment.
class AttachmentViewUrlDto {
  const AttachmentViewUrlDto({required this.url, required this.expiresAt});

  final Uri url;
  final DateTime expiresAt;

  factory AttachmentViewUrlDto.fromJson(Object? body) {
    final json = apiObject(body);
    final uri = Uri.tryParse(requiredString(json, 'url'));
    final expires = optionalDate(json, 'expires_at');
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const ServerFailure('Invalid attachment URL.');
    }
    if (expires == null) {
      throw const ServerFailure('Invalid attachment URL expiry.');
    }
    return AttachmentViewUrlDto(url: uri, expiresAt: expires);
  }
}

// ───────────────────────────── Comments ─────────────────────────────

enum ModerationStatus {
  pending,
  approved,
  rejected,
  unknown;

  static ModerationStatus parse(String? value) => switch (value) {
        'pending' => ModerationStatus.pending,
        'approved' || null || '' => ModerationStatus.approved,
        'rejected' => ModerationStatus.rejected,
        _ => ModerationStatus.unknown,
      };
}

class CommentDto {
  const CommentDto({
    required this.id,
    required this.body,
    required this.authorName,
    required this.moderationStatus,
    required this.replies,
    this.authorPhotoUrl,
    this.createdAt,
    this.isMine = false,
    this.isInstructor = false,
    this.parentId,
  });

  final String id;
  final String body;
  final String authorName;
  final ModerationStatus moderationStatus;
  final List<CommentDto> replies;
  final String? authorPhotoUrl;
  final DateTime? createdAt;
  final bool isMine;
  final bool isInstructor;
  final String? parentId;

  factory CommentDto.fromJson(Object? body) {
    final json = apiObject(body);
    return CommentDto(
      id: requiredString(json, 'id'),
      body: requiredString(json, 'body'),
      authorName: optionalString(json, 'author_name') ?? '—',
      moderationStatus:
          ModerationStatus.parse(optionalString(json, 'moderation_status')),
      replies: objectList(json['replies'], 'replies')
          .map<CommentDto>(CommentDto.fromJson)
          .toList(growable: false),
      authorPhotoUrl: optionalString(json, 'author_photo_url'),
      createdAt: optionalDate(json, 'created_at'),
      isMine: optionalBool(json, 'is_mine'),
      isInstructor: optionalBool(json, 'is_instructor'),
      parentId: optionalString(json, 'parent_id'),
    );
  }
}

// ───────────────────────────── Discussions ─────────────────────────────

class DiscussionThreadDto {
  const DiscussionThreadDto({
    required this.id,
    required this.title,
    required this.body,
    required this.authorName,
    required this.moderationStatus,
    this.createdAt,
    this.repliesCount = 0,
    this.isMine = false,
    this.resolved = false,
    this.replies = const [],
  });

  final String id;
  final String title;
  final String body;
  final String authorName;
  final ModerationStatus moderationStatus;
  final DateTime? createdAt;
  final int repliesCount;
  final bool isMine;
  final bool resolved;
  final List<CommentDto> replies;

  factory DiscussionThreadDto.fromJson(Object? body) {
    final json = apiObject(body);
    return DiscussionThreadDto(
      id: requiredString(json, 'id'),
      title: optionalString(json, 'title') ?? '—',
      body: requiredString(json, 'body'),
      authorName: optionalString(json, 'author_name') ?? '—',
      moderationStatus:
          ModerationStatus.parse(optionalString(json, 'moderation_status')),
      createdAt: optionalDate(json, 'created_at'),
      repliesCount: optionalInt(json, 'replies_count') ?? 0,
      isMine: optionalBool(json, 'is_mine'),
      resolved: optionalBool(json, 'resolved'),
      replies: objectList(json['replies'], 'replies')
          .map<CommentDto>(CommentDto.fromJson)
          .toList(growable: false),
    );
  }
}

// ───────────────────────────── Assessments ─────────────────────────────

/// Lecture quiz, module exam and level final exam share one contract; the
/// scope is carried in the path, not the payload.
enum AssessmentScope {
  lecture('lectures'),
  module('modules'),
  level('levels');

  const AssessmentScope(this.path);
  final String path;
}

class AssessmentEligibilityDto {
  const AssessmentEligibilityDto({
    required this.eligible,
    required this.reason,
    this.attemptsUsed = 0,
    this.attemptsAllowed,
    this.passScore,
    this.questionCount,
    this.timeLimitMinutes,
    this.nextAttemptAt,
    this.lastResult,
  });

  final bool eligible;

  /// Free-form server reason shown when [eligible] is false.
  final String? reason;
  final int attemptsUsed;
  final int? attemptsAllowed;
  final int? passScore;
  final int? questionCount;
  final int? timeLimitMinutes;
  final DateTime? nextAttemptAt;
  final AssessmentResultDto? lastResult;

  bool get hasAttemptsLeft =>
      attemptsAllowed == null || attemptsUsed < attemptsAllowed!;

  factory AssessmentEligibilityDto.fromJson(Object? body) {
    final json = apiObject(body);
    final last = json['last_result'];
    return AssessmentEligibilityDto(
      eligible: optionalBool(json, 'eligible'),
      reason: optionalString(json, 'reason'),
      attemptsUsed: optionalInt(json, 'attempts_used') ?? 0,
      attemptsAllowed: optionalInt(json, 'attempts_allowed'),
      passScore: optionalInt(json, 'pass_score'),
      questionCount: optionalInt(json, 'question_count'),
      timeLimitMinutes: optionalInt(json, 'time_limit_minutes'),
      nextAttemptAt: optionalDate(json, 'next_attempt_at'),
      lastResult: last == null ? null : AssessmentResultDto.fromJson(last),
    );
  }
}

class AssessmentQuestionDto {
  const AssessmentQuestionDto({
    required this.id,
    required this.prompt,
    required this.options,
    this.multiSelect = false,
  });

  final String id;
  final String prompt;
  final List<AssessmentOptionDto> options;
  final bool multiSelect;

  factory AssessmentQuestionDto.fromJson(Object? body) {
    final json = apiObject(body);
    final options = objectList(json['options'], 'options')
        .map<AssessmentOptionDto>(AssessmentOptionDto.fromJson)
        .toList(growable: false);
    if (options.length < 2) {
      throw const ServerFailure('A question needs at least two options.');
    }
    return AssessmentQuestionDto(
      id: requiredString(json, 'id'),
      prompt: requiredString(json, 'prompt'),
      options: options,
      multiSelect: optionalBool(json, 'multi_select'),
    );
  }
}

class AssessmentOptionDto {
  const AssessmentOptionDto({required this.id, required this.label});

  final String id;
  final String label;

  factory AssessmentOptionDto.fromJson(Object? body) {
    final json = apiObject(body);
    return AssessmentOptionDto(
      id: requiredString(json, 'id'),
      // The quiz screen keys answers on the option id, so `label` may be empty
      // but the id may not.
      label:
          optionalString(json, 'label') ?? optionalString(json, 'text') ?? '—',
    );
  }
}

class AssessmentResultDto {
  const AssessmentResultDto({
    required this.attemptId,
    required this.score,
    required this.total,
    required this.passed,
    this.passScore,
    this.submittedAt,
    this.answers = const [],
    this.certificateId,
  });

  final String attemptId;
  final int score;
  final int total;
  final bool passed;
  final int? passScore;
  final DateTime? submittedAt;
  final List<AssessmentAnswerReviewDto> answers;

  /// Set when passing this assessment issued a certificate.
  final String? certificateId;

  double get ratio => total <= 0 ? 0 : score / total;

  factory AssessmentResultDto.fromJson(Object? body) {
    final json = apiObject(body);
    return AssessmentResultDto(
      attemptId: requiredString(json, 'attempt_id'),
      score: requiredInt(json, 'score'),
      total: requiredInt(json, 'total'),
      passed: requiredBool(json, 'passed'),
      passScore: optionalInt(json, 'pass_score'),
      submittedAt: optionalDate(json, 'submitted_at'),
      answers: objectList(json['answers'], 'answers')
          .map<AssessmentAnswerReviewDto>(AssessmentAnswerReviewDto.fromJson)
          .toList(growable: false),
      certificateId: optionalString(json, 'certificate_id'),
    );
  }
}

class AssessmentAnswerReviewDto {
  const AssessmentAnswerReviewDto({
    required this.questionId,
    required this.correct,
    this.prompt,
    this.selectedOptionId,
    this.correctOptionId,
    this.explanation,
  });

  final String questionId;
  final bool correct;
  final String? prompt;
  final String? selectedOptionId;
  final String? correctOptionId;
  final String? explanation;

  factory AssessmentAnswerReviewDto.fromJson(Object? body) {
    final json = apiObject(body);
    return AssessmentAnswerReviewDto(
      questionId: requiredString(json, 'question_id'),
      correct: optionalBool(json, 'correct'),
      prompt: optionalString(json, 'prompt'),
      selectedOptionId: optionalString(json, 'selected_option_id'),
      correctOptionId: optionalString(json, 'correct_option_id'),
      explanation: optionalString(json, 'explanation'),
    );
  }
}

// ───────────────────────────── Certificates ─────────────────────────────

enum CertificateStatus {
  issued,
  pending,
  notEarned,
  revoked,
  unknown;

  static CertificateStatus parse(String? value) => switch (value) {
        'issued' => CertificateStatus.issued,
        'pending' => CertificateStatus.pending,
        'not_earned' || null || '' => CertificateStatus.notEarned,
        'revoked' => CertificateStatus.revoked,
        _ => CertificateStatus.unknown,
      };
}

class CertificateDto {
  const CertificateDto({
    required this.id,
    required this.title,
    required this.status,
    this.scopeLabel,
    this.serial,
    this.issuedAt,
    this.downloadable = false,
  });

  final String id;
  final String title;
  final CertificateStatus status;

  /// Human label for what the certificate covers (a level or a module).
  final String? scopeLabel;
  final String? serial;
  final DateTime? issuedAt;
  final bool downloadable;

  factory CertificateDto.fromJson(Object? body) {
    final json = apiObject(body);
    return CertificateDto(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      status: CertificateStatus.parse(optionalString(json, 'status')),
      scopeLabel: optionalString(json, 'scope_label'),
      serial: optionalString(json, 'serial'),
      issuedAt: optionalDate(json, 'issued_at'),
      downloadable: optionalBool(json, 'downloadable'),
    );
  }
}

// ───────────────────────────── Notifications ─────────────────────────────

class UnreadCountDto {
  const UnreadCountDto({required this.count});

  final int count;

  factory UnreadCountDto.fromJson(Object? body) {
    final json = apiObject(body);
    return UnreadCountDto(count: optionalInt(json, 'unread_count') ?? 0);
  }
}

// ───────────────────────────── Device ─────────────────────────────

enum DeviceChangeStatus {
  none,
  pending,
  approved,
  rejected,
  unknown;

  static DeviceChangeStatus parse(String? value) => switch (value) {
        null || '' || 'none' => DeviceChangeStatus.none,
        'pending' => DeviceChangeStatus.pending,
        'approved' => DeviceChangeStatus.approved,
        'rejected' => DeviceChangeStatus.rejected,
        _ => DeviceChangeStatus.unknown,
      };
}

class DeviceChangeRequestDto {
  const DeviceChangeRequestDto({
    required this.id,
    required this.status,
    this.reason,
    this.requestedAt,
    this.decidedAt,
    this.reviewerNote,
  });

  final String id;
  final DeviceChangeStatus status;
  final String? reason;
  final DateTime? requestedAt;
  final DateTime? decidedAt;
  final String? reviewerNote;

  factory DeviceChangeRequestDto.fromJson(Object? body) {
    final json = apiObject(body);
    return DeviceChangeRequestDto(
      id: requiredString(json, 'id'),
      status: DeviceChangeStatus.parse(optionalString(json, 'status')),
      reason: optionalString(json, 'reason'),
      requestedAt: optionalDate(json, 'requested_at'),
      decidedAt: optionalDate(json, 'decided_at'),
      reviewerNote: optionalString(json, 'reviewer_note'),
    );
  }
}

/// Current device binding plus any open change request.
class DeviceSessionDto {
  const DeviceSessionDto({
    required this.boundToThisDevice,
    this.deviceName,
    this.boundAt,
    this.openRequest,
  });

  final bool boundToThisDevice;
  final String? deviceName;
  final DateTime? boundAt;
  final DeviceChangeRequestDto? openRequest;

  factory DeviceSessionDto.fromJson(Object? body) {
    final json = apiObject(body);
    final open = json['open_request'];
    return DeviceSessionDto(
      boundToThisDevice:
          optionalBool(json, 'bound_to_this_device', fallback: true),
      deviceName: optionalString(json, 'device_name'),
      boundAt: optionalDate(json, 'bound_at'),
      openRequest: open == null ? null : DeviceChangeRequestDto.fromJson(open),
    );
  }
}
