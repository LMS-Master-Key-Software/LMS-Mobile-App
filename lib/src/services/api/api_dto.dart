import '../../utils/failure.dart';

Map<String, Object?> apiObject(Object? value) {
  if (value is! Map) {
    throw const ServerFailure('Invalid API response: expected an object.');
  }
  return value.map((key, item) => MapEntry(key.toString(), item));
}

Map<String, Object?> apiData(Object? body) {
  final root = apiObject(body);
  return apiObject(root.containsKey('data') ? root['data'] : root);
}

List<T> apiList<T>(Object? body, T Function(Object?) parseItem) {
  final Object? raw;
  if (body is List) {
    raw = body;
  } else {
    final root = apiObject(body);
    raw = root['data'] ?? root['items'];
  }
  if (raw is! List) {
    throw const ServerFailure('Invalid API response: expected a list.');
  }
  return raw.map(parseItem).toList(growable: false);
}

class ApiPage<T> {
  const ApiPage(
      {required this.items,
      required this.currentPage,
      required this.lastPage,
      required this.total});

  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int total;

  /// Whether another page follows this one.
  bool get hasMore => currentPage < lastPage;

  factory ApiPage.parse(Object? body, T Function(Object?) parseItem) {
    final root = apiObject(body);
    final rawItems = root['data'];
    if (rawItems is! List) {
      throw const ServerFailure('Invalid API response: expected a list.');
    }
    final meta = root['meta'] is Map ? apiObject(root['meta']) : root;
    // The meta block is not spelled consistently across the API: the lecture
    // asks endpoint sends `current_Page` / `last_Page` / `total_Items`, so
    // every spelling a delivered endpoint uses is accepted here rather than
    // in each repository.
    int number(List<String> keys, {int fallback = 0}) {
      for (final key in keys) {
        final value = meta[key];
        if (value is int) return value;
        if (value is String) {
          final parsed = int.tryParse(value);
          if (parsed != null) return parsed;
        }
      }
      return fallback;
    }

    final currentPage =
        number(const ['current_page', 'currentPage', 'current_Page']);
    final lastPage = number(const ['last_page', 'lastPage', 'last_Page']);
    final total =
        number(const ['total', 'total_items', 'total_Items', 'totalItems']);
    if (currentPage < 1 || lastPage < currentPage || total < 0) {
      throw const ServerFailure('Invalid API pagination metadata.');
    }
    return ApiPage(
      items: rawItems.map(parseItem).toList(growable: false),
      currentPage: currentPage,
      lastPage: lastPage,
      total: total,
    );
  }
}

class ApiCourseEntitlementDto {
  const ApiCourseEntitlementDto(
      {required this.courseId,
      required this.status,
      required this.activatedAt,
      this.expiresAt});

  final String courseId;
  final String status;
  final DateTime activatedAt;
  final DateTime? expiresAt;

  factory ApiCourseEntitlementDto.fromJson(Object? body) {
    final json = apiObject(body);
    final courseId = json['course_id'];
    final status = json['status'];
    final activatedAt = DateTime.tryParse('${json['activated_at'] ?? ''}');
    final rawExpiry = json['expires_at'];
    final expiresAt = rawExpiry == null
        ? null
        : DateTime.tryParse(rawExpiry is String ? rawExpiry : '');
    if (courseId is! String ||
        courseId.isEmpty ||
        status is! String ||
        activatedAt == null ||
        (rawExpiry != null && expiresAt == null) ||
        (expiresAt != null && !expiresAt.isAfter(activatedAt))) {
      throw const ServerFailure('Invalid course entitlement response.');
    }
    return ApiCourseEntitlementDto(
      courseId: courseId,
      status: status,
      activatedAt: activatedAt,
      expiresAt: expiresAt,
    );
  }
}

class ApiVerificationDto {
  const ApiVerificationDto(
      {required this.status,
      this.assignedLevel,
      this.rejectionReason,
      this.documentName});

  final String status;
  final int? assignedLevel;
  final String? rejectionReason;
  final String? documentName;

  factory ApiVerificationDto.fromJson(Object? body) {
    final json = apiObject(body);
    final status = json['status'];
    if (status is! String || status.isEmpty) {
      throw const ServerFailure('Invalid verification response.');
    }
    return ApiVerificationDto(
      status: status,
      assignedLevel:
          json['assigned_level'] is int ? json['assigned_level'] as int : null,
      rejectionReason: json['rejection_reason'] as String?,
      documentName: json['document_name'] as String?,
    );
  }
}

class ApiCourseDto {
  const ApiCourseDto(
      {required this.id,
      required this.title,
      required this.level,
      required this.entitlementStatus,
      this.description,
      this.lecturesCount});
  final String id;
  final String title;
  final int level;
  final String entitlementStatus;
  final String? description;
  final int? lecturesCount;

  factory ApiCourseDto.fromJson(Object? body) {
    final json = apiObject(body);
    final id = json['id'];
    final title = json['title'];
    final level = json['level'];
    final access = json['entitlement_status'];
    final description = json['description'];
    final lecturesCount = json['lectures_count'];
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        title.isEmpty ||
        level is! int ||
        access is! String ||
        (description != null && description is! String) ||
        (lecturesCount != null &&
            (lecturesCount is! int || lecturesCount < 0))) {
      throw const ServerFailure('Invalid course response.');
    }
    return ApiCourseDto(
        id: id,
        title: title,
        level: level,
        entitlementStatus: access,
        description: description as String?,
        lecturesCount: lecturesCount as int?);
  }
}

class ApiLectureDto {
  const ApiLectureDto(
      {required this.id,
      required this.title,
      required this.durationSeconds,
      required this.completed,
      this.chapterId,
      this.chapterTitle,
      this.hasVideo,
      this.hasQuiz,
      this.accessStatus,
      this.quizAssessmentId});
  final String id;
  final String title;
  final int durationSeconds;
  final bool completed;
  final String? chapterId;
  final String? chapterTitle;
  final bool? hasVideo;
  final bool? hasQuiz;
  final String? accessStatus;
  final String? quizAssessmentId;

  factory ApiLectureDto.fromJson(Object? body) {
    final json = apiObject(body);
    final id = json['id'];
    final title = json['title'];
    final duration = json['duration_seconds'];
    final chapterId = json['chapter_id'];
    final chapterTitle = json['chapter_title'];
    final hasVideo = json['has_video'];
    final hasQuiz = json['has_quiz'];
    final accessStatus = json['access_status'];
    final quizAssessmentId =
        json['quiz_assessment_id'] ?? json['assessment_id'];
    final completed = json['completed'];
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        title.isEmpty ||
        duration is! int ||
        duration < 0 ||
        completed is! bool ||
        (chapterId != null && chapterId is! String) ||
        (chapterTitle != null && chapterTitle is! String) ||
        (hasVideo != null && hasVideo is! bool) ||
        (hasQuiz != null && hasQuiz is! bool) ||
        (accessStatus != null && accessStatus is! String) ||
        (quizAssessmentId != null &&
            quizAssessmentId is! String &&
            quizAssessmentId is! int)) {
      throw const ServerFailure('Invalid lecture response.');
    }
    return ApiLectureDto(
        id: id,
        title: title,
        durationSeconds: duration,
        completed: completed,
        chapterId: chapterId as String?,
        chapterTitle: chapterTitle as String?,
        hasVideo: hasVideo as bool?,
        hasQuiz: hasQuiz as bool?,
        accessStatus: accessStatus as String?,
        quizAssessmentId: switch (quizAssessmentId) {
          final String value when value.isNotEmpty => value,
          final int value => '$value',
          _ => null,
        });
  }
}

class ApiLectureProgressDto {
  const ApiLectureProgressDto({
    required this.positionSeconds,
    required this.completed,
    this.watchedSeconds,
    this.updatedAt,
  });

  final int positionSeconds;
  final bool completed;
  final int? watchedSeconds;
  final DateTime? updatedAt;

  factory ApiLectureProgressDto.fromJson(Object? value) {
    final json = apiObject(value);
    final position = json['position_seconds'];
    final completed = json['completed'];
    final watched = json['watched_seconds'];
    final rawUpdatedAt = json['updated_at'];
    final updatedAt =
        rawUpdatedAt is String ? DateTime.tryParse(rawUpdatedAt) : null;
    if (position is! int ||
        position < 0 ||
        completed is! bool ||
        (watched != null && (watched is! int || watched < 0)) ||
        (rawUpdatedAt != null && updatedAt == null)) {
      throw const ServerFailure('Invalid lecture progress response.');
    }
    return ApiLectureProgressDto(
      positionSeconds: position,
      completed: completed,
      watchedSeconds: watched as int?,
      updatedAt: updatedAt,
    );
  }
}

class ApiCourseProgressDto {
  const ApiCourseProgressDto({
    required this.completedLectures,
    required this.totalLectures,
    this.lastLectureId,
    this.updatedAt,
  });

  final int completedLectures;
  final int totalLectures;
  final String? lastLectureId;
  final DateTime? updatedAt;

  factory ApiCourseProgressDto.fromJson(Object? value) {
    final json = apiObject(value);
    final completed = json['completed_lectures'];
    final total = json['total_lectures'];
    final lastLectureId = json['last_lecture_id'];
    final rawUpdatedAt = json['updated_at'];
    final updatedAt =
        rawUpdatedAt is String ? DateTime.tryParse(rawUpdatedAt) : null;
    if (completed is! int ||
        completed < 0 ||
        total is! int ||
        total < completed ||
        (lastLectureId != null && lastLectureId is! String) ||
        (rawUpdatedAt != null && updatedAt == null)) {
      throw const ServerFailure('Invalid course progress response.');
    }
    return ApiCourseProgressDto(
      completedLectures: completed,
      totalLectures: total,
      lastLectureId: lastLectureId as String?,
      updatedAt: updatedAt,
    );
  }
}

class ApiQuizQuestionDto {
  const ApiQuizQuestionDto(
      {required this.id, required this.prompt, required this.options});
  final String id;
  final String prompt;
  final List<ApiQuizOptionDto> options;

  factory ApiQuizQuestionDto.fromJson(Object? body) {
    final json = apiObject(body);
    final options = json['options'];
    if (json['id'] is! String ||
        json['prompt'] is! String ||
        options is! List) {
      throw const ServerFailure('Invalid quiz question response.');
    }
    return ApiQuizQuestionDto(
        id: json['id'] as String,
        prompt: json['prompt'] as String,
        options: options.map(ApiQuizOptionDto.fromJson).toList());
  }
}

class ApiQuizOptionDto {
  const ApiQuizOptionDto({required this.label, this.id});
  final String label;
  final String? id;

  factory ApiQuizOptionDto.fromJson(Object? body) {
    if (body is String) return ApiQuizOptionDto(label: body);
    final json = apiObject(body);
    final id = json['id'];
    final label = json['label'] ?? json['text'];
    if (label is! String || (id != null && id is! String)) {
      throw const ServerFailure('Invalid quiz option response.');
    }
    return ApiQuizOptionDto(label: label, id: id as String?);
  }
}

class ApiQuizResultDto {
  const ApiQuizResultDto(
      {required this.attemptId,
      required this.score,
      required this.total,
      required this.passed});
  final String attemptId;
  final int score;
  final int total;
  final bool passed;

  factory ApiQuizResultDto.fromJson(Object? body) {
    final json = apiObject(body);
    if (json['attempt_id'] is! String ||
        json['score'] is! int ||
        json['total'] is! int ||
        json['passed'] is! bool) {
      throw const ServerFailure('Invalid quiz result response.');
    }
    return ApiQuizResultDto(
        attemptId: json['attempt_id'] as String,
        score: json['score'] as int,
        total: json['total'] as int,
        passed: json['passed'] as bool);
  }
}

class ApiDiscussionPostDto {
  const ApiDiscussionPostDto(
      {required this.id,
      required this.body,
      required this.moderationStatus,
      this.parentId});
  final String id;
  final String body;
  final String moderationStatus;
  final String? parentId;

  factory ApiDiscussionPostDto.fromJson(Object? body) {
    final json = apiObject(body);
    if (json['id'] is! String ||
        json['body'] is! String ||
        json['moderation_status'] is! String) {
      throw const ServerFailure('Invalid discussion response.');
    }
    return ApiDiscussionPostDto(
        id: json['id'] as String,
        body: json['body'] as String,
        moderationStatus: json['moderation_status'] as String,
        parentId: json['parent_id'] as String?);
  }
}

class ApiNotificationDto {
  const ApiNotificationDto(
      {required this.id,
      required this.title,
      required this.body,
      required this.read,
      this.category,
      this.createdAt});
  final String id;
  final String title;
  final String body;
  final bool read;
  final String? category;
  final DateTime? createdAt;

  factory ApiNotificationDto.fromJson(Object? body) {
    final json = apiObject(body);
    if (json['id'] is! String ||
        json['title'] is! String ||
        json['body'] is! String) {
      throw const ServerFailure('Invalid notification response.');
    }
    final timestamp = json['created_at'];
    final createdAt = timestamp is String ? DateTime.tryParse(timestamp) : null;
    if (timestamp != null && createdAt == null) {
      throw const ServerFailure('Invalid notification timestamp.');
    }
    return ApiNotificationDto(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        read: json['read_at'] != null,
        category:
            json['category'] is String ? json['category'] as String : null,
        createdAt: createdAt);
  }
}

class ApiAnnouncementDto {
  const ApiAnnouncementDto({
    required this.id,
    required this.title,
    this.body,
    this.publishedAt,
  });

  final String id;
  final String title;
  final String? body;
  final DateTime? publishedAt;

  factory ApiAnnouncementDto.fromJson(Object? value) {
    final json = apiObject(value);
    final id = json['id'];
    final title = json['title'];
    final body = json['body'];
    final rawPublished = json['published_at'];
    final published = rawPublished == null
        ? null
        : DateTime.tryParse(rawPublished is String ? rawPublished : '');
    if (id is! String ||
        id.isEmpty ||
        title is! String ||
        title.isEmpty ||
        (body != null && body is! String) ||
        (rawPublished != null && published == null)) {
      throw const ServerFailure('Invalid announcement response.');
    }
    return ApiAnnouncementDto(
      id: id,
      title: title,
      body: body as String?,
      publishedAt: published,
    );
  }
}

class ApiDeviceDto {
  const ApiDeviceDto({
    required this.status,
    this.registeredDevice,
    this.boundAt,
    this.resetRequest,
  });

  final String status;
  final Map<String, Object?>? registeredDevice;
  final DateTime? boundAt;
  final Map<String, Object?>? resetRequest;

  factory ApiDeviceDto.fromJson(Object? value) {
    final json = apiObject(value);
    final status = json['status'];
    final registered = json['registered_device'];
    final rawBoundAt = json['bound_at'];
    final boundAt = rawBoundAt is String ? DateTime.tryParse(rawBoundAt) : null;
    final reset = json['reset_request'];
    if (status is! String ||
        status.isEmpty ||
        (registered != null && registered is! Map) ||
        (rawBoundAt != null && boundAt == null) ||
        (reset != null && reset is! Map)) {
      throw const ServerFailure('Invalid device response.');
    }
    return ApiDeviceDto(
      status: status,
      registeredDevice: registered == null ? null : apiObject(registered),
      boundAt: boundAt,
      resetRequest: reset == null ? null : apiObject(reset),
    );
  }
}
