import 'package:fpdart/fpdart.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../services/api/api_dto.dart';
import '../../../../services/mock/mock_api.dart';
import '../../../../utils/failure.dart';
import '../../../../utils/typedefs.dart';
import '../../domain/repositories/academy_repositories.dart';

/// Mock implementations backed by `assets/mock_api/*.json`.
///
/// The fixtures are the same JSON the real API is specified to return, so the
/// DTO parsing exercised here is the parsing that will run against Laravel.
/// Swapping to the real backend is a configuration change, not a code change.
///
/// Every repository accepts a [MockBehavior] so a screen can be driven through
/// empty, locked, validation, network and slow states without a server.

List<T> _list<T>(Object? body, T Function(Object?) parse) {
  final root = apiObject(body);
  final raw = root['data'];
  if (raw is! List) {
    throw const ServerFailure('Invalid fixture: expected a list.');
  }
  return raw.map(parse).toList(growable: false);
}

Map<String, Object?> _data(Object? body) => apiData(body);

class MockAccountRepository implements AccountRepository {
  MockAccountRepository(this._api, {this.behavior});

  final MockApi _api;
  final MockBehavior? behavior;

  CandidateProfileDto? _profileOverride;
  bool _passwordChanged = false;

  @override
  FutureEither<AccountFlagsDto> flags() async {
    final result = await _api.read('account_flags', behavior: behavior);
    return result.flatMap((body) {
      try {
        final dto = AccountFlagsDto.fromJson(_data(body));
        if (!_passwordChanged) return right(dto);
        // Reflect the in-session password change so the gate opens.
        return right(AccountFlagsDto(
          isNewlyRegistered: false,
          passwordChangeRequired: false,
          profileComplete: _profileOverride?.profileComplete ?? false,
          passwordChangedAt: DateTime.now(),
        ));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEitherVoid changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (newPassword.length < 8) {
      return left(const ValidationFailure(
          'The password must be at least 8 characters.'));
    }
    final result = await _api.read('account_flags', behavior: behavior);
    return result.map((_) {
      _passwordChanged = true;
    });
  }

  @override
  FutureEither<CandidateProfileDto> profile() async {
    final cached = _profileOverride;
    if (cached != null) return right(cached);
    final result = await _api.read('profile', behavior: behavior);
    return result.flatMap((body) {
      try {
        return right(CandidateProfileDto.fromJson(_data(body)));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<CandidateProfileDto> updateProfile(
      CandidateProfileDto profile) async {
    if (profile.name.trim().isEmpty) {
      return left(const ValidationFailure('The name field is required.'));
    }
    if ((profile.country ?? '').trim().isEmpty) {
      return left(const ValidationFailure('The country field is required.'));
    }
    final result = await _api.read('profile', behavior: behavior);
    return result.flatMap((body) {
      try {
        final base = CandidateProfileDto.fromJson(_data(body));
        final updated = CandidateProfileDto(
          id: base.id,
          // The email is server-owned and is never taken from the form.
          email: base.email,
          name: profile.name,
          profileComplete: true,
          phone: profile.phone,
          address: profile.address,
          country: profile.country,
          city: profile.city,
          education: profile.education,
          photoUrl: base.photoUrl,
          assignedLevelId: base.assignedLevelId,
        );
        _profileOverride = updated;
        return right(updated);
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }
}

class MockLearningCatalogRepository implements LearningCatalogRepository {
  MockLearningCatalogRepository(this._api, {this.behavior});

  final MockApi _api;
  final MockBehavior? behavior;

  /// Release pins handed out by [startLevel], keyed by level id.
  final Map<String, LevelProgressDto> _pins = {};

  @override
  FutureEither<List<LevelDto>> myLearning() async {
    final result = await _api.read('learning', behavior: behavior);
    return result.flatMap((body) {
      try {
        return right(_list(body, LevelDto.fromJson));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<ModuleDto> module(String moduleId) async {
    final result = await myLearning();
    return result.flatMap((levels) {
      for (final level in levels) {
        for (final module in level.modules) {
          if (module.id == moduleId) return right(module);
        }
      }
      return left(const NotFoundFailure('The requested item was not found.'));
    });
  }

  /// Walks the fixture tree, mirroring `GET /v1/lectures/{lecture}`.
  @override
  FutureEither<LectureSummaryDto> lecture(String lectureId) async {
    final result = await myLearning();
    return result.flatMap((levels) {
      for (final level in levels) {
        for (final module in level.modules) {
          for (final lecture in module.lectures) {
            if (lecture.id == lectureId) return right(lecture);
          }
        }
      }
      return left(const NotFoundFailure('The requested item was not found.'));
    });
  }

  /// There is no local fixture for a signed download, and inventing one would
  /// put a fake URL in front of a reviewer.
  @override
  FutureEither<ResourceDownloadDto> resourceDownload(String resourceId) async =>
      left(const BackendUnavailableFailure(
          'Resource downloads need the real API.'));

  @override
  FutureEither<LevelDto> level(String levelId) async {
    final result = await myLearning();
    return result.flatMap((levels) {
      for (final level in levels) {
        if (level.id == levelId) return right(level);
      }
      return left(const NotFoundFailure('The requested item was not found.'));
    });
  }

  /// Mirrors the idempotent server behaviour: the first call pins the start,
  /// every later call returns that same pin.
  @override
  FutureEither<LevelProgressDto> startLevel(String levelId) async {
    final pinned = _pins[levelId];
    if (pinned != null) return right(pinned);
    final result = await _api.read('level_progress', behavior: behavior);
    return result.flatMap((body) {
      try {
        final dto = LevelProgressDto.fromJson(body);
        _pins[levelId] = dto;
        return right(dto);
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<LevelProgressDto?> levelProgress(String levelId) async {
    final pinned = _pins[levelId];
    if (pinned != null) return right(pinned);
    // No pin yet: the fixture mirrors `{"data": null}` from the server.
    final result =
        await _api.read('level_progress_not_started', behavior: behavior);
    return result.flatMap((body) {
      try {
        return right(LevelProgressDto.fromEnvelope(body));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }
}

class MockLectureAttachmentsRepository implements LectureAttachmentsRepository {
  const MockLectureAttachmentsRepository(this._api, {this.behavior});

  final MockApi _api;
  final MockBehavior? behavior;

  @override
  FutureEither<List<LectureAttachmentDto>> attachments(
    String courseId,
    String lectureId,
  ) async {
    final result = await _api.read('attachments', behavior: behavior);
    return result.flatMap((body) {
      try {
        return right(_list(body, LectureAttachmentDto.fromJson));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<AttachmentViewUrlDto> viewUrl(
    String courseId,
    String lectureId,
    String attachmentId,
  ) async {
    final result = await _api.read('attachment_view_url', behavior: behavior);
    return result.flatMap((body) {
      try {
        return right(AttachmentViewUrlDto.fromJson(_data(body)));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }
}

class MockCommentsRepository implements CommentsRepository {
  MockCommentsRepository(this._api, {this.behavior});

  final MockApi _api;
  final MockBehavior? behavior;

  final List<CommentDto> _added = [];
  var _sequence = 0;

  @override
  FutureEither<ApiPage<CommentDto>> comments(
    String scope,
    String id, {
    int page = 1,
  }) async {
    final result = await _api.read('comments', behavior: behavior);
    return result.flatMap((body) {
      try {
        final parsed = ApiPage.parse(body, CommentDto.fromJson);
        return right(ApiPage<CommentDto>(
          items: [..._added, ...parsed.items],
          currentPage: parsed.currentPage,
          lastPage: parsed.lastPage,
          total: parsed.total + _added.length,
        ));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<CommentDto> addComment(
      String scope, String id, String body) async {
    if (body.trim().isEmpty) {
      return left(const ValidationFailure('The comment cannot be empty.'));
    }
    final result = await _api.read('comments', behavior: behavior);
    return result.map((_) {
      final comment = CommentDto(
        id: 'cmt_local_${++_sequence}',
        body: body.trim(),
        authorName: 'Kareem Emad',
        // New comments wait for moderation, like the real contract.
        moderationStatus: ModerationStatus.pending,
        replies: const [],
        createdAt: DateTime.now(),
        isMine: true,
      );
      _added.insert(0, comment);
      return comment;
    });
  }

  @override
  FutureEither<CommentDto> reply(
    String scope,
    String id,
    String commentId,
    String body,
  ) async {
    if (body.trim().isEmpty) {
      return left(const ValidationFailure('The reply cannot be empty.'));
    }
    final result = await _api.read('comments', behavior: behavior);
    return result.map((_) => CommentDto(
          id: 'cmt_local_reply_${++_sequence}',
          body: body.trim(),
          authorName: 'Kareem Emad',
          moderationStatus: ModerationStatus.pending,
          replies: const [],
          createdAt: DateTime.now(),
          isMine: true,
          parentId: commentId,
        ));
  }
}

/// `assets/mock_api/lecture_asks.json`, shaped exactly like
/// `GET /v1/lectures/{lecture}/asks` — the same odd `meta` spelling included,
/// so the parsing exercised here is the parsing that runs against Laravel.
class MockLectureAskRepository implements LectureAskRepository {
  MockLectureAskRepository(this._api, {this.behavior});

  final MockApi _api;
  final MockBehavior? behavior;

  /// Asks posted during the session, newest first, so a submit is visible on
  /// the next read the way the real endpoint makes it visible.
  final List<LectureQuestionDto> _added = [];
  var _sequence = 0;

  @override
  FutureEither<ApiPage<LectureQuestionDto>> asks(
    String lectureId, {
    int page = 1,
  }) async {
    final result = await _api.read('lecture_asks', behavior: behavior);
    return result.flatMap((body) {
      try {
        final parsed = ApiPage.parse(body, LectureQuestionDto.fromJson);
        // The fixture is a single page, so locally added asks belong on the
        // first one only.
        return right(ApiPage<LectureQuestionDto>(
          items: page <= 1 ? [..._added, ...parsed.items] : parsed.items,
          currentPage: parsed.currentPage,
          lastPage: parsed.lastPage,
          total: parsed.total + _added.length,
        ));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<LectureQuestionDto> submitAsk(
    String lectureId,
    String body,
  ) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      return left(const ValidationFailure(
        'The body field is required.',
        fieldErrors: {
          'body': ['The body field is required.']
        },
      ));
    }
    if (trimmed.length > LectureAskRepository.maxBodyLength) {
      return left(const ValidationFailure(
        'The body field must not be greater than 2000 characters.',
        fieldErrors: {
          'body': ['The body field must not be greater than 2000 characters.']
        },
      ));
    }
    final result = await _api.read('lecture_asks', behavior: behavior);
    return result.map((_) {
      final ask = LectureQuestionDto(
        id: 'ask_local_${++_sequence}',
        body: trimmed,
        authorName: 'Kareem Emad',
        authorId: 'me',
        askedAt: DateTime.now(),
        isMine: true,
      );
      _added.insert(0, ask);
      return ask;
    });
  }
}

class MockDiscussionsRepository implements DiscussionsRepository {
  MockDiscussionsRepository(this._api, {this.behavior});

  final MockApi _api;
  final MockBehavior? behavior;

  final List<DiscussionThreadDto> _added = [];
  var _sequence = 0;

  @override
  FutureEither<ApiPage<DiscussionThreadDto>> threads(
    String moduleId, {
    int page = 1,
  }) async {
    final result = await _api.read('discussions', behavior: behavior);
    return result.flatMap((body) {
      try {
        final parsed = ApiPage.parse(body, DiscussionThreadDto.fromJson);
        return right(ApiPage<DiscussionThreadDto>(
          items: [..._added, ...parsed.items],
          currentPage: parsed.currentPage,
          lastPage: parsed.lastPage,
          total: parsed.total + _added.length,
        ));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<DiscussionThreadDto> thread(String moduleId, String id) async {
    for (final thread in _added) {
      if (thread.id == id) return right(thread);
    }
    final result = await _api.read('discussion_detail', behavior: behavior);
    return result.flatMap((body) {
      try {
        return right(DiscussionThreadDto.fromJson(_data(body)));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<DiscussionThreadDto> start(
    String moduleId, {
    required String title,
    required String body,
  }) async {
    if (title.trim().isEmpty || body.trim().isEmpty) {
      return left(
          const ValidationFailure('A title and a message are required.'));
    }
    final result = await _api.read('discussions', behavior: behavior);
    return result.map((_) {
      final thread = DiscussionThreadDto(
        id: 'dsc_local_${++_sequence}',
        title: title.trim(),
        body: body.trim(),
        authorName: 'Kareem Emad',
        moderationStatus: ModerationStatus.pending,
        createdAt: DateTime.now(),
        isMine: true,
      );
      _added.insert(0, thread);
      return thread;
    });
  }

  @override
  FutureEither<CommentDto> reply(
      String moduleId, String id, String body) async {
    if (body.trim().isEmpty) {
      return left(const ValidationFailure('The reply cannot be empty.'));
    }
    final result = await _api.read('discussions', behavior: behavior);
    return result.map((_) => CommentDto(
          id: 'dsc_local_reply_${++_sequence}',
          body: body.trim(),
          authorName: 'Kareem Emad',
          moderationStatus: ModerationStatus.pending,
          replies: const [],
          createdAt: DateTime.now(),
          isMine: true,
          parentId: id,
        ));
  }
}

class MockAssessmentsRepository implements AssessmentsRepository {
  const MockAssessmentsRepository(this._api, {this.behavior});

  final MockApi _api;
  final MockBehavior? behavior;

  @override
  FutureEither<AssessmentEligibilityDto> eligibility(
    AssessmentScope scope,
    String id,
  ) async {
    final result =
        await _api.read('assessment_eligibility', behavior: behavior);
    return result.flatMap((body) {
      try {
        return right(AssessmentEligibilityDto.fromJson(_data(body)));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<List<AssessmentQuestionDto>> questions(
    AssessmentScope scope,
    String id,
  ) async {
    final result = await _api.read('assessment_questions', behavior: behavior);
    return result.flatMap((body) {
      try {
        return right(_list(body, AssessmentQuestionDto.fromJson));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<AssessmentResultDto> submit(
    AssessmentScope scope,
    String id,
    Map<String, String> answers,
  ) async {
    if (answers.isEmpty) {
      return left(const ValidationFailure('Answer every question first.'));
    }
    // Grading stays server-owned; the fixture carries the graded attempt and
    // the mock only scores the answers that were actually sent.
    final questionsResult = await questions(scope, id);
    final resultBody = await _api.read('assessment_result', behavior: behavior);
    return resultBody.flatMap((body) {
      try {
        final graded = AssessmentResultDto.fromJson(_data(body));
        final total = questionsResult.fold(
          (_) => graded.total,
          (list) => list.isEmpty ? graded.total : list.length,
        );
        var score = 0;
        for (final review in graded.answers) {
          if (answers[review.questionId] == review.correctOptionId) score++;
        }
        final passScore = graded.passScore ?? 70;
        final percent = total <= 0 ? 0 : (score * 100) ~/ total;
        return right(AssessmentResultDto(
          attemptId: graded.attemptId,
          score: score,
          total: total,
          passed: percent >= passScore,
          passScore: passScore,
          submittedAt: DateTime.now(),
          answers: [
            for (final review in graded.answers)
              AssessmentAnswerReviewDto(
                questionId: review.questionId,
                correct: answers[review.questionId] == review.correctOptionId,
                prompt: review.prompt,
                selectedOptionId: answers[review.questionId],
                correctOptionId: review.correctOptionId,
                explanation: review.explanation,
              ),
          ],
          certificateId: percent >= passScore ? graded.certificateId : null,
        ));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<AssessmentResultDto> attempt(
    AssessmentScope scope,
    String id,
    String attemptId,
  ) async {
    final result = await _api.read('assessment_result', behavior: behavior);
    return result.flatMap((body) {
      try {
        return right(AssessmentResultDto.fromJson(_data(body)));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }
}

class MockCertificatesRepository implements CertificatesRepository {
  const MockCertificatesRepository(this._api, {this.behavior});

  final MockApi _api;
  final MockBehavior? behavior;

  @override
  FutureEither<List<CertificateDto>> certificates() async {
    final result = await _api.read('certificates', behavior: behavior);
    return result.flatMap((body) {
      try {
        return right(_list(body, CertificateDto.fromJson));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<AttachmentViewUrlDto> fileUrl(String certificateId) async {
    final result = await _api.read('certificate_file_url', behavior: behavior);
    return result.flatMap((body) {
      try {
        return right(AttachmentViewUrlDto.fromJson(_data(body)));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }
}

class MockNotificationsRepository implements NotificationsRepository {
  MockNotificationsRepository(this._api, {this.behavior});

  final MockApi _api;
  final MockBehavior? behavior;

  final Set<String> _read = {};
  bool _allRead = false;

  @override
  FutureEither<ApiPage<ApiNotificationDto>> list({int page = 1}) async {
    final result = await _api.read('notifications', behavior: behavior);
    return result.flatMap((body) {
      try {
        final parsed = ApiPage.parse(body, ApiNotificationDto.fromJson);
        return right(ApiPage<ApiNotificationDto>(
          items: [
            for (final item in parsed.items)
              ApiNotificationDto(
                id: item.id,
                title: item.title,
                body: item.body,
                read: item.read || _allRead || _read.contains(item.id),
                category: item.category,
                createdAt: item.createdAt,
              ),
          ],
          currentPage: parsed.currentPage,
          lastPage: parsed.lastPage,
          total: parsed.total,
        ));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<int> unreadCount() async {
    final result = await list();
    return result.map((page) => page.items.where((item) => !item.read).length);
  }

  @override
  FutureEitherVoid markRead(String id) async {
    final result = await _api.read('notifications', behavior: behavior);
    return result.map((_) {
      _read.add(id);
    });
  }

  @override
  FutureEitherVoid markAllRead() async {
    final result = await _api.read('notifications', behavior: behavior);
    return result.map((_) {
      _allRead = true;
    });
  }
}

class MockDeviceRepository implements DeviceRepository {
  MockDeviceRepository(this._api, {this.behavior});

  final MockApi _api;
  final MockBehavior? behavior;

  DeviceChangeRequestDto? _open;

  @override
  FutureEither<DeviceSessionDto> session() async {
    final result = await _api.read('device_session', behavior: behavior);
    return result.flatMap((body) {
      try {
        final parsed = DeviceSessionDto.fromJson(_data(body));
        return right(DeviceSessionDto(
          boundToThisDevice: parsed.boundToThisDevice,
          deviceName: parsed.deviceName,
          boundAt: parsed.boundAt,
          openRequest: _open ?? parsed.openRequest,
        ));
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }

  @override
  FutureEither<DeviceChangeRequestDto> requestChange(String reason) async {
    if (reason.trim().isEmpty) {
      return left(const ValidationFailure('A reason is required.'));
    }
    if (_open != null) {
      return left(
          const ConflictFailure('A device change request is already open.'));
    }
    final result = await _api.read('device_change_request', behavior: behavior);
    return result.flatMap((body) {
      try {
        final parsed = DeviceChangeRequestDto.fromJson(_data(body));
        _open = DeviceChangeRequestDto(
          id: parsed.id,
          status: parsed.status,
          reason: reason.trim(),
          requestedAt: DateTime.now(),
        );
        return right(_open!);
      } catch (error, stackTrace) {
        return left(Failure.fromException(error, stackTrace));
      }
    });
  }
}
