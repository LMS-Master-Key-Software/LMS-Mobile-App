import '../../features/dental/domain/lecture_video.dart';
import '../../utils/failure.dart';
import 'api_dto.dart';
import 'lecture_video_source.dart';

/// Parsing helpers shared by the academy DTOs.
///
/// Parsing is deliberately defensive: unknown enum members degrade to a safe
/// default instead of throwing, and optional fields accept `null`. Only a
/// missing or mistyped *required* field is an error, because that means the
/// server broke the contract.
String requiredString(Map<String, Object?> json, String key) {
  final value = json[key];
  // Every id in the API is declared `integer`, so JSON delivers it as a
  // number. Rejecting that would fail the whole learning tree on the first
  // real response, so a number is accepted and rendered as its digits.
  if (value is num) return '$value';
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

/// Reads a flag, tolerating the shapes a JSON API actually sends.
///
/// A bare `value is bool` check is unsafe here: a backend that serialises a
/// tinyint sends `1`/`0`, which would silently fall back to [fallback]. For
/// `locked` that turns a locked lecture into an open one, so 1/0 and
/// "true"/"false" are read as the booleans they stand for. Anything the
/// server did not send at all still falls back.
bool optionalBool(Map<String, Object?> json, String key,
    {bool fallback = false}) {
  final value = json[key];
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final text = value.trim().toLowerCase();
    if (text == 'true' || text == '1') return true;
    if (text == 'false' || text == '0') return false;
  }
  return fallback;
}

int requiredInt(Map<String, Object?> json, String key, {int fallback = 0}) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  // بدل ما يضرب إيرور، هيرجع القيمة الافتراضية لو الحقل مش موجود
  return fallback;
}

int? optionalInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.toInt();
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

/// Orders a list by the server's `sort_order`.
///
/// The payload order is kept for ties: `List.sort` is not stable in Dart, so
/// the original index is the tiebreaker. Without it, two modules sharing a
/// `sort_order` could swap places between two reads of the same response.
List<T> sortedBySortOrder<T>(List<T> items, int Function(T) sortOrderOf) {
  final indexed = items.indexed.toList()
    ..sort((a, b) {
      final byOrder = sortOrderOf(a.$2).compareTo(sortOrderOf(b.$2));
      return byOrder != 0 ? byOrder : a.$1.compareTo(b.$1);
    });
  return indexed.map((entry) => entry.$2).toList(growable: false);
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

/// The program a level belongs to, as `levels[].program` returns it.
///
/// Only `id` and `title` are served today; the title is what the My Learning
/// header shows.
class ProgramDto {
  const ProgramDto({required this.id, required this.title});

  final String id;
  final String title;

  factory ProgramDto.fromJson(Object? body) {
    final json = apiObject(body);
    return ProgramDto(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
    );
  }
}

class LevelDto {
  const LevelDto({
    required this.id,
    required this.sortOrder,
    required this.title,
    required this.locked,
    required this.lockReason,
    required this.modules,
    this.programId,
    this.slug,
    this.program,
    this.description,
    this.completedModules = 0,
    this.totalModules = 0,
    this.hasFinalExam = false,
    this.finalExamAssessmentId,
  });

  final String id;

  /// `sort_order` — the server's ordering, also the level's display number.
  final int sortOrder;
  final String title;
  final bool locked;
  final LockReason lockReason;

  /// Already ordered by `sort_order`.
  final List<ModuleDto> modules;
  final String? programId;
  final String? slug;

  /// `null` when the response did not embed the program.
  final ProgramDto? program;
  final String? description;
  final int completedModules;
  final int totalModules;
  final bool hasFinalExam;
  final String? finalExamAssessmentId;

  factory LevelDto.fromJson(Object? body) {
    final json = apiObject(body);
    return LevelDto(
      id: requiredString(json, 'id'),
      // The API names this `sort_order`; `number` is accepted as the older
      // spelling so a mixed deployment does not collapse every level to 1.
      sortOrder: optionalInt(json, 'sort_order') ??
          optionalInt(json, 'number') ??
          1,
      title: requiredString(json, 'title'),
      locked: optionalBool(json, 'locked'),
      lockReason: LockReason.parse(optionalString(json, 'lock_reason')),
      modules: sortedBySortOrder(
        objectList(json['modules'], 'modules')
            .map<ModuleDto>(ModuleDto.fromJson)
            .toList(),
        (module) => module.sortOrder,
      ),
      programId: optionalString(json, 'program_id'),
      slug: optionalString(json, 'slug'),
      program: json['program'] == null
          ? null
          : ProgramDto.fromJson(json['program']),
      description: optionalString(json, 'description'),
      completedModules: optionalInt(json, 'completed_modules') ?? 0,
      totalModules: optionalInt(json, 'total_modules') ?? 0,
      hasFinalExam: optionalBool(json, 'has_final_exam'),
      finalExamAssessmentId: optionalString(json, 'final_exam_assessment_id') ??
          optionalString(json, 'assessment_id'),
    );
  }
}

/// Server-owned level lifecycle. The client never computes these values.
enum LevelProgressStatus {
  inProgress,
  completed,
  unknown;

  static LevelProgressStatus parse(String? value) =>
      switch (value?.trim().toLowerCase()) {
        'in_progress' ||
        'in-progress' ||
        'inprogress' ||
        'started' =>
          LevelProgressStatus.inProgress,
        'completed' ||
        'complete' ||
        'finished' =>
          LevelProgressStatus.completed,
        _ => LevelProgressStatus.unknown,
      };
}

/// `POST /v1/levels/{level}/start` and `GET /v1/levels/{level}/progress`.
///
/// The server owns the completion decision and the pinned [releaseVersion].
/// The app must never derive `completed` from counted modules or lectures:
/// the API does not return the requirement list at all.
class LevelProgressDto {
  const LevelProgressDto({
    required this.status,
    this.startedAt,
    required this.releaseVersion,
    this.completedAt,
    this.levelId,
  });

  final LevelProgressStatus status;

  /// When the pin was taken, when the server reported it.
  final DateTime? startedAt;

  /// Non-null only once the server reports `completed`.
  final DateTime? completedAt;

  /// The release the candidate is pinned to. A newer published release does
  /// not move an existing pin, so the app never asks for a restart.
  final int releaseVersion;
  final String? levelId;

  bool get isCompleted => status == LevelProgressStatus.completed;
  bool get isInProgress => status == LevelProgressStatus.inProgress;

  factory LevelProgressDto.fromJson(Object? body) {
    final json = apiData(body);
    return LevelProgressDto(
      status: LevelProgressStatus.parse(optionalString(json, 'status')),
      // `started_at` and `release_version` appear in no published schema.
      // `status` is the value this payload exists to carry, so a thin
      // response degrades to a pin without a date rather than throwing the
      // completion signal away with it.
      startedAt: optionalDate(json, 'started_at'),
      completedAt: optionalDate(json, 'completed_at'),
      releaseVersion: optionalInt(json, 'release_version') ?? 0,
      levelId:
          optionalString(json, 'level_id') ?? optionalString(json, 'level'),
    );
  }

  /// Parses a progress envelope where `data: null` is a valid answer.
  ///
  /// `null` means "no pin yet" — the level has not been started. It is not an
  /// error and must never be rendered as one.
  static LevelProgressDto? fromEnvelope(Object? body) {
    if (body == null) return null;
    if (body is Map && body.containsKey('data') && body['data'] == null) {
      return null;
    }
    return LevelProgressDto.fromJson(body);
  }
}

class ModuleDto {
  const ModuleDto({
    required this.id,
    required this.title,
    required this.locked,
    required this.lockReason,
    required this.lectures,
    this.sortOrder = 0,
    this.lecturesCount = 0,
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

  /// Empty in the level tree: `levels[].modules[]` carries counts only. The
  /// lectures themselves arrive from `GET /v1/modules/{module}`.
  final List<LectureSummaryDto> lectures;

  /// `sort_order` — the server's ordering within its level.
  final int sortOrder;

  /// `lectures_count` — how many lectures the module has.
  ///
  /// This is the only lecture number the level tree returns. It is a total,
  /// not a completed/total pair: the API serves no per-module completion, so
  /// [completedLectures] stays 0 against this backend.
  final int lecturesCount;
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
      sortOrder: optionalInt(json, 'sort_order') ?? 0,
      // Falls back to the embedded list so a module fetched on its own still
      // reports a count.
      lecturesCount: optionalInt(json, 'lectures_count') ??
          objectList(json['lectures'], 'lectures').length,
      description: optionalString(json, 'description'),
      completedLectures: optionalInt(json, 'completed_lectures') ?? 0,
      totalLectures: optionalInt(json, 'total_lectures') ?? 0,
      hasExam: optionalBool(json, 'has_exam'),
      examAssessmentId: optionalString(json, 'exam_assessment_id') ??
          optionalString(json, 'assessment_id'),
    );
  }
}

/// A downloadable file attached to a lecture.
///
/// The file itself is never in this payload: [id] is exchanged for a
/// short-lived signed URL through `GET /v1/resources/{resource}/download`.
class LectureResourceDto {
  const LectureResourceDto({
    required this.id,
    required this.title,
    this.mimeType,
    this.sizeBytes,
  });

  final String id;
  final String title;
  final String? mimeType;
  final int? sizeBytes;

  bool get isPdf => mimeType == 'application/pdf';

  factory LectureResourceDto.fromJson(Object? body) {
    final json = apiObject(body);
    return LectureResourceDto(
      id: requiredString(json, 'id'),
      title: optionalString(json, 'title') ??
          optionalString(json, 'name') ??
          optionalString(json, 'file_name') ??
          '—',
      mimeType:
          optionalString(json, 'mime_type') ?? optionalString(json, 'type'),
      sizeBytes: optionalInt(json, 'size_bytes') ?? optionalInt(json, 'size'),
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
    this.resources = const [],
    this.video,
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

  /// The playable video, read straight from `GET /v1/lectures/{lecture}`.
  ///
  /// There is no playback-authorization call: the API returns the video with
  /// the lecture. `null` means this lecture has no video attached — a normal
  /// state, not an error. List payloads (level / module trees) usually omit
  /// the video fields, so this is `null` there and populated on the detail
  /// call.
  final VideoPlaybackSource? video;

  /// Files on the lecture. Absent from a list payload, present on
  /// `GET /v1/lectures/{lecture}`; an empty list is normal either way.
  final List<LectureResourceDto> resources;

  factory LectureSummaryDto.fromJson(Object? body) {
    final json = apiObject(body);
    final video = LectureVideoSource.fromJson(json);
    return LectureSummaryDto(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      locked: optionalBool(json, 'locked'),
      lockReason: LockReason.parse(optionalString(json, 'lock_reason')),
      completed: optionalBool(json, 'completed'),
      durationSeconds: optionalInt(json, 'duration_seconds') ?? 0,
      video: video,
      // A resolved video proves there is one even when the flag is absent.
      hasVideo: video != null || optionalBool(json, 'has_video', fallback: true),
      hasQuiz: optionalBool(json, 'has_quiz'),
      attachmentsCount: optionalInt(json, 'attachments_count') ?? 0,
      quizAssessmentId: optionalString(json, 'quiz_assessment_id') ??
          optionalString(json, 'assessment_id'),
      resources: objectList(
        json['resources'] ?? json['learning_resources'],
        'resources',
      ).map<LectureResourceDto>(LectureResourceDto.fromJson).toList(
            growable: false,
          ),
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

class ResourceDownloadDto {
  const ResourceDownloadDto({
    required this.url,
    this.expiresAt,
    this.fileName,
    this.mimeType,
  });

  final Uri url;
  final DateTime? expiresAt;
  final String? fileName;
  final String? mimeType;

  factory ResourceDownloadDto.fromJson(Object? body) {
    final json = apiData(body);
    final rawUrl = json['url'] ?? json['download_url'] ?? json['signed_url'];
    final uri = Uri.tryParse(rawUrl is String ? rawUrl.trim() : '');
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const ServerFailure('Invalid resource download URL.');
    }
    final rawExpiry = json['expires_at'];
    final expiresAt = rawExpiry == null
        ? null
        : DateTime.tryParse(rawExpiry is String ? rawExpiry.trim() : '');
    if (rawExpiry != null && expiresAt == null) {
      throw const ServerFailure('Invalid resource download expiry.');
    }
    return ResourceDownloadDto(
      url: uri,
      expiresAt: expiresAt,
      fileName:
          optionalString(json, 'file_name') ?? optionalString(json, 'filename'),
      mimeType: optionalString(json, 'mime_type'),
    );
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

// ───────────────────────────── Announcements ─────────────────────────────

/// One academy announcement, read-only for the candidate.
///
/// Shape of `GET /v1/candidate/announcements`. Not delivered yet — see
/// `PendingAnnouncementsRepository`.
class AnnouncementDto {
  const AnnouncementDto({
    required this.id,
    required this.title,
    this.body,
    this.publishedAt,
  });

  final String id;
  final String title;
  final String? body;
  final DateTime? publishedAt;

  factory AnnouncementDto.fromJson(Object? body) {
    final json = apiObject(body);
    return AnnouncementDto(
      id: requiredString(json, 'id'),
      title: requiredString(json, 'title'),
      body: optionalString(json, 'body') ?? optionalString(json, 'content'),
      publishedAt: optionalDate(json, 'published_at') ??
          optionalDate(json, 'created_at'),
    );
  }
}

// ───────────────────────────── Lecture Q&A ─────────────────────────────

/// One ask a candidate posted on a lecture.
///
/// Shape of `GET /v1/lectures/{lecture}/asks` and of the `data` a successful
/// `POST` to the same path returns:
///
/// ```json
/// { "id": 42, "body": "…", "created_at": "2026-11-24T08:15:30+00:00",
///   "author": { "id": 7, "name": "Ahmed Ali" } }
/// ```
///
/// The delivered contract carries no reply, so [answer] stays `null` against
/// the real API; it is parsed when present so an embedded reply would render
/// without a client change.
///
/// [authorId] is the author's id as digits, which is how the screen decides
/// whether an ask is the signed-in candidate's own — the payload carries no
/// `is_mine` flag.
class LectureQuestionDto {
  const LectureQuestionDto({
    required this.id,
    required this.body,
    required this.authorName,
    this.authorId,
    this.askedAt,
    this.answer,
    this.isMine = false,
  });

  final String id;
  final String body;
  final String authorName;

  /// `author.id`. `null` only when the payload omits the author object.
  final String? authorId;
  final DateTime? askedAt;

  /// The instructor's reply, when the payload carries one. `null` is the
  /// normal state — a normal state, not an error.
  final LectureAnswerDto? answer;

  /// Server-declared ownership, kept for payloads that send `is_mine`. The
  /// delivered contract does not, so prefer [isAuthoredBy].
  final bool isMine;

  bool get isAnswered => answer != null;

  /// Whether [userId] wrote this ask. Falls back to the server flag when the
  /// author id is missing, and ids are compared as digits because `/v1/me`
  /// reports the id as a string while the ask payload reports a number.
  bool isAuthoredBy(String? userId) {
    if (authorId == null || userId == null || userId.isEmpty) return isMine;
    return authorId == userId;
  }

  factory LectureQuestionDto.fromJson(Object? body) {
    final json = apiObject(body);
    final reply = json['answer'] ?? json['reply'];
    final author = json['author'] is Map ? apiObject(json['author']) : null;
    return LectureQuestionDto(
      id: requiredString(json, 'id'),
      body: requiredString(json, 'body'),
      authorName: (author == null ? null : optionalString(author, 'name')) ??
          optionalString(json, 'author_name') ??
          '—',
      authorId: author == null ? null : optionalString(author, 'id'),
      askedAt:
          optionalDate(json, 'asked_at') ?? optionalDate(json, 'created_at'),
      answer: reply == null ? null : LectureAnswerDto.fromJson(reply),
      isMine: optionalBool(json, 'is_mine'),
    );
  }
}

/// An instructor reply. Read-only: candidates never author one.
class LectureAnswerDto {
  const LectureAnswerDto({
    required this.body,
    required this.authorName,
    this.answeredAt,
  });

  final String body;
  final String authorName;
  final DateTime? answeredAt;

  factory LectureAnswerDto.fromJson(Object? body) {
    final json = apiObject(body);
    return LectureAnswerDto(
      body: requiredString(json, 'body'),
      authorName: optionalString(json, 'author_name') ?? '—',
      answeredAt:
          optionalDate(json, 'answered_at') ?? optionalDate(json, 'created_at'),
    );
  }
}
