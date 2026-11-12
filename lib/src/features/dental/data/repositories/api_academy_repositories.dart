import '../../../../services/api/academy_dto.dart';
import '../../../../services/api/api_contract.dart';
import '../../../../services/api/api_dto.dart';
import '../../../../services/api/backend_api_client.dart';
import '../../../../utils/failure.dart';
import '../../../../utils/typedefs.dart';
import '../../domain/repositories/academy_repositories.dart';

/// Real implementations. Each one calls the matching `ApiContract` path
/// through the shared [BackendApiClient], so the Firebase ID token,
/// `X-Installation-Secret` and `X-Device-Id` headers are attached by the
/// existing `AuthTokenInterceptor`.
///
/// None of these endpoints exist on the server yet; they are the contract the
/// Laravel work is specified against.

List<T> _dataList<T>(Object? body, T Function(Object?) parse) {
  final root = apiObject(body);
  final raw = root['data'] ?? root['items'];
  if (raw is! List) {
    throw const ServerFailure('Invalid API response: expected a list.');
  }
  return raw.map(parse).toList(growable: false);
}

class ApiAccountRepository implements AccountRepository {
  const ApiAccountRepository(this._client);

  final BackendApiClient _client;

  @override
  FutureEither<AccountFlagsDto> flags() => _client.request(
        'GET',
        ApiContract.accountFlags,
        decode: (body) => AccountFlagsDto.fromJson(apiData(body)),
      );

  @override
  FutureEitherVoid changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final result = await _client.request<Object?>(
      'POST',
      ApiContract.changePassword,
      data: {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': newPassword,
      },
      decode: (body) => body,
    );
    return result.map((_) {});
  }

  @override
  FutureEither<CandidateProfileDto> profile() => _client.request(
        'GET',
        ApiContract.profile,
        decode: (body) => CandidateProfileDto.fromJson(apiData(body)),
      );

  @override
  FutureEither<CandidateProfileDto> updateProfile(
          CandidateProfileDto profile) =>
      _client.request(
        'PATCH',
        ApiContract.profile,
        data: profile.toUpdateJson(),
        decode: (body) => CandidateProfileDto.fromJson(apiData(body)),
      );
}

class ApiLearningCatalogRepository implements LearningCatalogRepository {
  const ApiLearningCatalogRepository(this._client);

  final BackendApiClient _client;

  @override
  FutureEither<List<LevelDto>> myLearning() => _client.request(
        'GET',
        ApiContract.myLearning,
        decode: (body) => _dataList(body, LevelDto.fromJson),
      );

  @override
  FutureEither<ModuleDto> module(String moduleId) => _client.request(
        'GET',
        ApiContract.module(moduleId),
        decode: (body) => ModuleDto.fromJson(apiData(body)),
      );
}

class ApiLectureAttachmentsRepository implements LectureAttachmentsRepository {
  const ApiLectureAttachmentsRepository(this._client);

  final BackendApiClient _client;

  @override
  FutureEither<List<LectureAttachmentDto>> attachments(
    String courseId,
    String lectureId,
  ) =>
      _client.request(
        'GET',
        ApiContract.lectureAttachments(courseId, lectureId),
        decode: (body) => _dataList(body, LectureAttachmentDto.fromJson),
      );

  @override
  FutureEither<AttachmentViewUrlDto> viewUrl(
    String courseId,
    String lectureId,
    String attachmentId,
  ) =>
      _client.request(
        'POST',
        ApiContract.lectureAttachmentView(courseId, lectureId, attachmentId),
        decode: (body) => AttachmentViewUrlDto.fromJson(apiData(body)),
      );
}

class ApiCommentsRepository implements CommentsRepository {
  const ApiCommentsRepository(this._client);

  final BackendApiClient _client;

  @override
  FutureEither<ApiPage<CommentDto>> comments(
    String scope,
    String id, {
    int page = 1,
  }) =>
      _client.request(
        'GET',
        ApiContract.comments(scope, id),
        query: {'page': page},
        decode: (body) => ApiPage.parse(body, CommentDto.fromJson),
      );

  @override
  FutureEither<CommentDto> addComment(String scope, String id, String body) =>
      _client.request(
        'POST',
        ApiContract.comments(scope, id),
        data: {'body': body},
        decode: (result) => CommentDto.fromJson(apiData(result)),
      );

  @override
  FutureEither<CommentDto> reply(
    String scope,
    String id,
    String commentId,
    String body,
  ) =>
      _client.request(
        'POST',
        ApiContract.commentReplies(scope, id, commentId),
        data: {'body': body},
        decode: (result) => CommentDto.fromJson(apiData(result)),
      );
}

class ApiDiscussionsRepository implements DiscussionsRepository {
  const ApiDiscussionsRepository(this._client);

  final BackendApiClient _client;

  @override
  FutureEither<ApiPage<DiscussionThreadDto>> threads(
    String moduleId, {
    int page = 1,
  }) =>
      _client.request(
        'GET',
        ApiContract.discussions(moduleId),
        query: {'page': page},
        decode: (body) => ApiPage.parse(body, DiscussionThreadDto.fromJson),
      );

  @override
  FutureEither<DiscussionThreadDto> thread(String moduleId, String id) =>
      _client.request(
        'GET',
        ApiContract.discussion(moduleId, id),
        decode: (body) => DiscussionThreadDto.fromJson(apiData(body)),
      );

  @override
  FutureEither<DiscussionThreadDto> start(
    String moduleId, {
    required String title,
    required String body,
  }) =>
      _client.request(
        'POST',
        ApiContract.discussions(moduleId),
        data: {'title': title, 'body': body},
        decode: (result) => DiscussionThreadDto.fromJson(apiData(result)),
      );

  @override
  FutureEither<CommentDto> reply(String moduleId, String id, String body) =>
      _client.request(
        'POST',
        ApiContract.discussionReplies(moduleId, id),
        data: {'body': body},
        decode: (result) => CommentDto.fromJson(apiData(result)),
      );
}

class ApiAssessmentsRepository implements AssessmentsRepository {
  const ApiAssessmentsRepository(this._client);

  final BackendApiClient _client;

  @override
  FutureEither<AssessmentEligibilityDto> eligibility(
    AssessmentScope scope,
    String id,
  ) =>
      _client.request(
        'GET',
        ApiContract.assessmentEligibility(scope.path, id),
        decode: (body) => AssessmentEligibilityDto.fromJson(apiData(body)),
      );

  @override
  FutureEither<List<AssessmentQuestionDto>> questions(
    AssessmentScope scope,
    String id,
  ) =>
      _client.request(
        'GET',
        ApiContract.assessmentQuestions(scope.path, id),
        decode: (body) => _dataList(body, AssessmentQuestionDto.fromJson),
      );

  @override
  FutureEither<AssessmentResultDto> submit(
    AssessmentScope scope,
    String id,
    Map<String, String> answers,
  ) =>
      _client.request(
        'POST',
        ApiContract.scopedAssessmentAttempts(scope.path, id),
        data: {'answers': answers},
        decode: (body) => AssessmentResultDto.fromJson(apiData(body)),
      );

  @override
  FutureEither<AssessmentResultDto> attempt(
    AssessmentScope scope,
    String id,
    String attemptId,
  ) =>
      _client.request(
        'GET',
        ApiContract.assessmentAttempt(scope.path, id, attemptId),
        decode: (body) => AssessmentResultDto.fromJson(apiData(body)),
      );
}

class ApiCertificatesRepository implements CertificatesRepository {
  const ApiCertificatesRepository(this._client);

  final BackendApiClient _client;

  @override
  FutureEither<List<CertificateDto>> certificates() => _client.request(
        'GET',
        ApiContract.certificates,
        decode: (body) => _dataList(body, CertificateDto.fromJson),
      );

  @override
  FutureEither<AttachmentViewUrlDto> fileUrl(String certificateId) =>
      _client.request(
        'POST',
        ApiContract.certificateFile(certificateId),
        decode: (body) => AttachmentViewUrlDto.fromJson(apiData(body)),
      );
}

class ApiNotificationsRepository implements NotificationsRepository {
  const ApiNotificationsRepository(this._client);

  final BackendApiClient _client;

  @override
  FutureEither<ApiPage<ApiNotificationDto>> list({int page = 1}) =>
      _client.request(
        'GET',
        ApiContract.notifications,
        query: {'page': page},
        decode: (body) => ApiPage.parse(body, ApiNotificationDto.fromJson),
      );

  @override
  FutureEither<int> unreadCount() => _client.request(
        'GET',
        ApiContract.notificationsUnreadCount,
        decode: (body) => UnreadCountDto.fromJson(apiData(body)).count,
      );

  @override
  FutureEitherVoid markRead(String id) async {
    final result = await _client.request<Object?>(
      'PATCH',
      ApiContract.notification(id),
      data: {'read': true},
      decode: (body) => body,
    );
    return result.map((_) {});
  }

  @override
  FutureEitherVoid markAllRead() async {
    final result = await _client.request<Object?>(
      'POST',
      ApiContract.notificationsReadAll,
      decode: (body) => body,
    );
    return result.map((_) {});
  }
}

class ApiDeviceRepository implements DeviceRepository {
  const ApiDeviceRepository(this._client);

  final BackendApiClient _client;

  @override
  FutureEither<DeviceSessionDto> session() => _client.request(
        'GET',
        ApiContract.device,
        decode: (body) => DeviceSessionDto.fromJson(apiData(body)),
      );

  @override
  FutureEither<DeviceChangeRequestDto> requestChange(String reason) =>
      _client.request(
        'POST',
        ApiContract.deviceChangeRequests,
        data: {'reason': reason},
        decode: (body) => DeviceChangeRequestDto.fromJson(apiData(body)),
      );
}
