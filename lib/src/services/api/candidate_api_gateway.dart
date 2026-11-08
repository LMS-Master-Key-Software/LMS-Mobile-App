import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../features/dental/domain/lecture_video.dart';
import '../../utils/typedefs.dart';
import '../../utils/failure.dart';
import 'api_contract.dart';
import 'api_dto.dart';
import 'backend_api_client.dart';

/// Typed transport contracts for proposed candidate endpoints. No endpoint
/// here is considered live until a backend contract test verifies it.
class CandidateApiGateway implements LectureVideoRepository {
  const CandidateApiGateway(this.client);
  final BackendApiClient client;

  FutureEither<ApiVerificationDto> verification() =>
      client.request('GET', ApiContract.verification,
          decode: (body) => ApiVerificationDto.fromJson(apiData(body)));

  FutureEither<ApiVerificationDto> uploadDocument(
          Uint8List bytes, String filename,
          {CancelToken? cancelToken, ProgressCallback? onProgress}) =>
      client.upload(ApiContract.document,
          bytes: bytes,
          filename: filename,
          cancelToken: cancelToken,
          onSendProgress: onProgress,
          decode: (body) => ApiVerificationDto.fromJson(apiData(body)));

  FutureEither<ApiVerificationDto> replaceDocument(
          Uint8List bytes, String filename,
          {CancelToken? cancelToken, ProgressCallback? onProgress}) =>
      client.upload(ApiContract.document,
          method: 'PUT',
          bytes: bytes,
          filename: filename,
          cancelToken: cancelToken,
          onSendProgress: onProgress,
          decode: (body) => ApiVerificationDto.fromJson(apiData(body)));

  FutureEither<ApiPage<Map<String, Object?>>> levels({int page = 1}) =>
      client.request('GET', ApiContract.levels,
          query: {'page': page},
          decode: (body) => ApiPage.parse(body, apiObject));

  FutureEither<ApiPage<ApiCourseEntitlementDto>> entitlements({int page = 1}) =>
      client.request('GET', ApiContract.entitlements,
          query: {'page': page},
          decode: (body) =>
              ApiPage.parse(body, ApiCourseEntitlementDto.fromJson));

  FutureEither<ApiPage<ApiCourseDto>> courses(
          {int page = 1, int perPage = 20, int? level}) =>
      client.request('GET', ApiContract.courses,
          query: {
            'page': page,
            'per_page': perPage,
            if (level != null) 'level': level,
          },
          decode: (body) => ApiPage.parse(body, ApiCourseDto.fromJson));

  FutureEither<ApiPage<ApiCourseDto>> myCourses(
          {int page = 1, int perPage = 20}) =>
      client.request('GET', ApiContract.myCourses,
          query: {'page': page, 'per_page': perPage},
          decode: (body) => ApiPage.parse(body, ApiCourseDto.fromJson));

  FutureEither<ApiCourseDto> course(String id) =>
      ApiContract.isValidResourceId(id)
          ? client.request('GET', ApiContract.course(id),
              decode: (body) => ApiCourseDto.fromJson(apiData(body)))
          : _invalidResourceId();

  FutureEither<ApiCourseProgressDto> courseProgress(String id,
          {CancelToken? cancelToken}) =>
      ApiContract.isValidResourceId(id)
          ? client.request('GET', ApiContract.courseProgress(id),
              cancelToken: cancelToken,
              decode: (body) => ApiCourseProgressDto.fromJson(apiData(body)))
          : _invalidResourceId();

  FutureEither<ApiPage<ApiLectureDto>> lectures(String courseId,
          {int page = 1, int perPage = 50, CancelToken? cancelToken}) =>
      ApiContract.isValidResourceId(courseId)
          ? client.request('GET', ApiContract.lectures(courseId),
              query: {'page': page, 'per_page': perPage},
              cancelToken: cancelToken,
              decode: (body) => ApiPage.parse(body, ApiLectureDto.fromJson))
          : _invalidResourceId();

  FutureEither<ApiLectureDto> lecture(String courseId, String lectureId,
          {CancelToken? cancelToken}) =>
      _validLecturePath(courseId, lectureId)
          ? client.request('GET', ApiContract.lecture(courseId, lectureId),
              cancelToken: cancelToken,
              decode: (body) => ApiLectureDto.fromJson(apiData(body)))
          : _invalidResourceId();

  @override
  FutureEither<LecturePlaybackAuthorization> authorizePlayback(
    String courseId,
    String lectureId, {
    CancelToken? cancelToken,
  }) async {
    if (!_validLecturePath(courseId, lectureId)) return _invalidResourceId();
    final result = await client.request(
      'POST',
      ApiContract.playback(courseId, lectureId),
      cancelToken: cancelToken,
      decode: (body) => ApiPlaybackDto.fromJson(apiData(body)),
    );
    return result.map((dto) => dto.authorization);
  }

  FutureEither<ApiLectureProgressDto> lectureProgress(
          String courseId, String lectureId, {CancelToken? cancelToken}) =>
      _validLecturePath(courseId, lectureId)
          ? client.request(
              'GET', ApiContract.lectureProgress(courseId, lectureId),
              cancelToken: cancelToken,
              decode: (body) => ApiLectureProgressDto.fromJson(apiData(body)))
          : _invalidResourceId();

  FutureEither<ApiLectureProgressDto> saveLectureProgress(
          String courseId, String lectureId,
          {required int positionSeconds,
          required int watchedSeconds,
          required bool completed,
          CancelToken? cancelToken}) =>
      _validLecturePath(courseId, lectureId)
          ? client.request(
              'PUT', ApiContract.lectureProgress(courseId, lectureId),
              data: {
                'position_seconds': positionSeconds,
                'watched_seconds': watchedSeconds,
                'completed': completed
              },
              cancelToken: cancelToken,
              decode: (body) => ApiLectureProgressDto.fromJson(apiData(body)))
          : _invalidResourceId();

  FutureEither<ApiPage<ApiQuizQuestionDto>> quizQuestions(
          String courseId, String lectureId) =>
      client.request('GET', ApiContract.quiz(courseId, lectureId),
          decode: (body) => ApiPage.parse(body, ApiQuizQuestionDto.fromJson));

  FutureEither<ApiQuizResultDto> submitQuiz(
          String courseId, String lectureId, Map<String, String> answers) =>
      client.request('POST', ApiContract.quizAttempts(courseId, lectureId),
          data: {'answers': answers},
          decode: (body) => ApiQuizResultDto.fromJson(apiData(body)));

  FutureEither<ApiPage<ApiQuizResultDto>> quizAttempts(
          String courseId, String lectureId, {int page = 1}) =>
      client.request('GET', ApiContract.quizAttempts(courseId, lectureId),
          query: {'page': page},
          decode: (body) => ApiPage.parse(body, ApiQuizResultDto.fromJson));

  FutureEither<Map<String, Object?>> reviewQuiz(
          String courseId, String lectureId, String attemptId) =>
      client.request(
          'GET', ApiContract.quizAttempt(courseId, lectureId, attemptId),
          decode: apiData);

  FutureEither<ApiPage<ApiDiscussionPostDto>> lectureAsk(
          String courseId, String lectureId, {int page = 1}) =>
      client.request('GET', ApiContract.lectureAsk(courseId, lectureId),
          query: {'page': page},
          decode: (body) => ApiPage.parse(body, ApiDiscussionPostDto.fromJson));

  FutureEither<ApiDiscussionPostDto> postAsk(
          String courseId, String lectureId, String body, {String? parentId}) =>
      client.request('POST', ApiContract.lectureAsk(courseId, lectureId),
          data: {'body': body, if (parentId != null) 'parent_id': parentId},
          decode: (result) => ApiDiscussionPostDto.fromJson(apiData(result)));

  FutureEither<ApiPage<ApiDiscussionPostDto>> conversation(String courseId,
          {int page = 1}) =>
      client.request('GET', ApiContract.conversation(courseId),
          query: {'page': page},
          decode: (body) => ApiPage.parse(body, ApiDiscussionPostDto.fromJson));

  FutureEither<ApiDiscussionPostDto> postConversation(
          String courseId, String body, {String? parentId}) =>
      client.request('POST', ApiContract.conversation(courseId),
          data: {'body': body, if (parentId != null) 'parent_id': parentId},
          decode: (result) => ApiDiscussionPostDto.fromJson(apiData(result)));

  FutureEither<bool> reportAsk(
          String courseId, String lectureId, String postId, String reason) =>
      client.request(
          'POST', '${ApiContract.askPost(courseId, lectureId, postId)}/reports',
          data: {'reason': reason}, decode: (_) => true);

  FutureEither<bool> reportConversationPost(
          String courseId, String postId, String reason) =>
      client.request(
          'POST', '${ApiContract.conversationPost(courseId, postId)}/reports',
          data: {'reason': reason}, decode: (_) => true);

  FutureEither<ApiPage<ApiAnnouncementDto>> announcements(String courseId,
          {int page = 1}) =>
      client.request('GET', ApiContract.announcements(courseId),
          query: {'page': page},
          decode: (body) => ApiPage.parse(body, ApiAnnouncementDto.fromJson));

  FutureEither<ApiAnnouncementDto> announcement(String courseId, String id) =>
      ApiContract.isValidResourceId(courseId) &&
              ApiContract.isValidResourceId(id)
          ? client.request('GET', ApiContract.announcement(courseId, id),
              decode: (body) => ApiAnnouncementDto.fromJson(apiData(body)))
          : _invalidResourceId();

  FutureEither<ApiPage<ApiAnnouncementDto>> announcementFeed({int page = 1}) =>
      client.request('GET', ApiContract.announcementFeed,
          query: {'page': page},
          decode: (body) => ApiPage.parse(body, ApiAnnouncementDto.fromJson));

  FutureEither<ApiAnnouncementDto> feedAnnouncement(String id) =>
      ApiContract.isValidResourceId(id)
          ? client.request('GET', ApiContract.feedAnnouncement(id),
              decode: (body) => ApiAnnouncementDto.fromJson(apiData(body)))
          : _invalidResourceId();

  FutureEither<ApiPage<ApiNotificationDto>> notifications({int page = 1}) =>
      client.request('GET', ApiContract.notifications,
          query: {'page': page},
          decode: (body) => ApiPage.parse(body, ApiNotificationDto.fromJson));

  FutureEither<ApiNotificationDto> notification(String id) =>
      ApiContract.isValidResourceId(id)
          ? client.request('GET', ApiContract.notification(id),
              decode: (body) => ApiNotificationDto.fromJson(apiData(body)))
          : _invalidResourceId();

  FutureEither<bool> markNotificationRead(String id) =>
      ApiContract.isValidResourceId(id)
          ? client.request('PATCH', ApiContract.notification(id),
              data: {'read': true}, decode: (_) => true)
          : _invalidResourceId();

  FutureEither<Map<String, Object?>> notificationPreferences() => client
      .request('GET', ApiContract.notificationPreferences, decode: apiData);

  FutureEither<Map<String, Object?>> updateNotificationPreferences(
          Map<String, bool> preferences) =>
      client.request('PUT', ApiContract.notificationPreferences,
          data: preferences, decode: apiData);

  FutureEither<Map<String, Object?>> settings() =>
      client.request('GET', ApiContract.settings, decode: apiData);

  FutureEither<Map<String, Object?>> updateSettings(
          Map<String, Object?> changes) =>
      client.request('PATCH', ApiContract.settings,
          data: changes, decode: apiData);

  FutureEither<bool> endBackendSession() =>
      client.request('DELETE', ApiContract.session, decode: (_) => true);

  FutureEither<bool> registerPushToken(String token, String platform) =>
      client.request('POST', ApiContract.pushTokens,
          data: {'token': token, 'platform': platform}, decode: (_) => true);

  FutureEither<ApiDeviceDto> device() =>
      client.request('GET', ApiContract.device,
          decode: (body) => ApiDeviceDto.fromJson(apiData(body)));

  FutureEither<Map<String, Object?>> requestDeviceReset(String reason) =>
      client.request('POST', ApiContract.deviceReset,
          data: {'reason': reason}, decode: apiData);

  FutureEither<Map<String, Object?>> supportRequest(
          String subject, String message) =>
      client.request('POST', ApiContract.support,
          data: {'subject': subject, 'message': message}, decode: apiData);

  FutureEither<bool> deleteAccount(String confirmation) =>
      client.request('DELETE', ApiContract.account,
          data: {'confirmation': confirmation}, decode: (_) => true);

  FutureEither<Map<String, Object?>> appVersion(String platform) =>
      client.request('GET', ApiContract.appVersion,
          query: {'platform': platform}, decode: apiData);

  bool _validLecturePath(String courseId, String lectureId) =>
      ApiContract.isValidResourceId(courseId) &&
      ApiContract.isValidResourceId(lectureId);

  FutureEither<T> _invalidResourceId<T>() async =>
      left(const ValidationFailure('Invalid course or lecture identifier.'));
}
