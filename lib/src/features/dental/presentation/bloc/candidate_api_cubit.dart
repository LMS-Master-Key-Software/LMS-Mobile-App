import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:dio/dio.dart';

import '../../../../services/api/api_dto.dart';
import '../../../../services/api/candidate_api_gateway.dart';
import '../../../../utils/async_state.dart';
import '../../../../utils/failure.dart';
import '../../../../utils/typedefs.dart';

class CandidateApiState {
  const CandidateApiState({
    this.catalog = const RequestInitial<ApiPage<ApiCourseDto>>(),
    this.myCourses = const RequestInitial<ApiPage<ApiCourseDto>>(),
    this.courses = const {},
    this.courseProgress = const {},
    this.lectures = const {},
    this.lectureDetails = const {},
    this.playback = const {},
    this.progress = const {},
    this.quizzes = const {},
    this.quizResults = const {},
    this.discussions = const {},
    this.notifications = const RequestInitial<ApiPage<ApiNotificationDto>>(),
    this.notificationDetails = const {},
    this.announcements = const RequestInitial<ApiPage<ApiAnnouncementDto>>(),
    this.announcementDetails = const {},
    this.device = const RequestInitial<ApiDeviceDto>(),
    this.appVersion = const RequestInitial<Map<String, Object?>>(),
  });

  final RequestState<ApiPage<ApiCourseDto>> catalog;
  final RequestState<ApiPage<ApiCourseDto>> myCourses;
  final Map<String, RequestState<ApiCourseDto>> courses;
  final Map<String, RequestState<ApiCourseProgressDto>> courseProgress;
  final Map<String, RequestState<ApiPage<ApiLectureDto>>> lectures;
  final Map<String, RequestState<ApiLectureDto>> lectureDetails;
  final Map<String, RequestState<ApiPlaybackDto>> playback;
  final Map<String, RequestState<ApiLectureProgressDto>> progress;
  final Map<String, RequestState<ApiPage<ApiQuizQuestionDto>>> quizzes;
  final Map<String, RequestState<ApiQuizResultDto>> quizResults;
  final Map<String, RequestState<ApiPage<ApiDiscussionPostDto>>> discussions;
  final RequestState<ApiPage<ApiNotificationDto>> notifications;
  final Map<String, RequestState<ApiNotificationDto>> notificationDetails;
  final RequestState<ApiPage<ApiAnnouncementDto>> announcements;
  final Map<String, RequestState<ApiAnnouncementDto>> announcementDetails;
  final RequestState<ApiDeviceDto> device;
  final RequestState<Map<String, Object?>> appVersion;

  CandidateApiState copyWith({
    RequestState<ApiPage<ApiCourseDto>>? catalog,
    RequestState<ApiPage<ApiCourseDto>>? myCourses,
    Map<String, RequestState<ApiCourseDto>>? courses,
    Map<String, RequestState<ApiCourseProgressDto>>? courseProgress,
    Map<String, RequestState<ApiPage<ApiLectureDto>>>? lectures,
    Map<String, RequestState<ApiLectureDto>>? lectureDetails,
    Map<String, RequestState<ApiPlaybackDto>>? playback,
    Map<String, RequestState<ApiLectureProgressDto>>? progress,
    Map<String, RequestState<ApiPage<ApiQuizQuestionDto>>>? quizzes,
    Map<String, RequestState<ApiQuizResultDto>>? quizResults,
    Map<String, RequestState<ApiPage<ApiDiscussionPostDto>>>? discussions,
    RequestState<ApiPage<ApiNotificationDto>>? notifications,
    Map<String, RequestState<ApiNotificationDto>>? notificationDetails,
    RequestState<ApiPage<ApiAnnouncementDto>>? announcements,
    Map<String, RequestState<ApiAnnouncementDto>>? announcementDetails,
    RequestState<ApiDeviceDto>? device,
    RequestState<Map<String, Object?>>? appVersion,
  }) =>
      CandidateApiState(
        catalog: catalog ?? this.catalog,
        myCourses: myCourses ?? this.myCourses,
        courses: courses ?? this.courses,
        courseProgress: courseProgress ?? this.courseProgress,
        lectures: lectures ?? this.lectures,
        lectureDetails: lectureDetails ?? this.lectureDetails,
        playback: playback ?? this.playback,
        progress: progress ?? this.progress,
        quizzes: quizzes ?? this.quizzes,
        quizResults: quizResults ?? this.quizResults,
        discussions: discussions ?? this.discussions,
        notifications: notifications ?? this.notifications,
        notificationDetails: notificationDetails ?? this.notificationDetails,
        announcements: announcements ?? this.announcements,
        announcementDetails: announcementDetails ?? this.announcementDetails,
        device: device ?? this.device,
        appVersion: appVersion ?? this.appVersion,
      );
}

class CandidateApiCubit extends Cubit<CandidateApiState> {
  CandidateApiCubit(this.gateway) : super(const CandidateApiState());

  final CandidateApiGateway gateway;
  int _generation = 0;
  final Map<String, int> _requestSequences = {};

  void resetForAccountChange() {
    _generation++;
    _requestSequences.clear();
    emit(const CandidateApiState());
  }

  void clearPlaybackAuthorization(String courseId, String lectureId) {
    if (isClosed) return;
    final playback =
        Map<String, RequestState<ApiPlaybackDto>>.of(state.playback)
          ..remove(_lectureKey(courseId, lectureId));
    emit(state.copyWith(playback: playback));
  }

  int _beginRequest(String key) =>
      _requestSequences.update(key, (value) => value + 1, ifAbsent: () => 1);

  bool _isCurrentRequest(String key, int sequence, int accountGeneration) =>
      !isClosed &&
      accountGeneration == _generation &&
      _requestSequences[key] == sequence;

  Future<void> loadCatalog({int page = 1, int? level}) async {
    final generation = _generation;
    emit(state.copyWith(catalog: const RequestLoading()));
    final result = await _loadAllPages<ApiCourseDto>(
        (nextPage) => gateway.courses(page: nextPage, level: level));
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(
      catalog: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  Future<void> loadMyCourses({int page = 1}) async {
    final generation = _generation;
    emit(state.copyWith(myCourses: const RequestLoading()));
    final result = await _loadAllPages<ApiCourseDto>(
        (nextPage) => gateway.myCourses(page: nextPage));
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(
      myCourses: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  Future<void> loadCourse(String id) async {
    final generation = _generation;
    emit(state.copyWith(courses: {
      ...state.courses,
      id: const RequestLoading(),
    }));
    final result = await gateway.course(id);
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(courses: {
      ...state.courses,
      id: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> loadCourseProgress(String id, {CancelToken? cancelToken}) async {
    final generation = _generation;
    final requestKey = 'course-progress:$id';
    final sequence = _beginRequest(requestKey);
    emit(state.copyWith(courseProgress: {
      ...state.courseProgress,
      id: const RequestLoading(),
    }));
    final result = await gateway.courseProgress(id, cancelToken: cancelToken);
    if (!_isCurrentRequest(requestKey, sequence, generation)) return;
    emit(state.copyWith(courseProgress: {
      ...state.courseProgress,
      id: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> loadLectures(String courseId, {CancelToken? cancelToken}) async {
    final generation = _generation;
    final requestKey = 'lectures:$courseId';
    final sequence = _beginRequest(requestKey);
    emit(state.copyWith(lectures: {
      ...state.lectures,
      courseId: const RequestLoading(),
    }));
    final result = await _loadAllPages<ApiLectureDto>((nextPage) =>
        gateway.lectures(courseId, page: nextPage, cancelToken: cancelToken));
    if (!_isCurrentRequest(requestKey, sequence, generation)) return;
    emit(state.copyWith(lectures: {
      ...state.lectures,
      courseId: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> loadLecture(String courseId, String lectureId,
      {CancelToken? cancelToken}) async {
    final generation = _generation;
    final key = _lectureKey(courseId, lectureId);
    final requestKey = 'lecture:$key';
    final sequence = _beginRequest(requestKey);
    emit(state.copyWith(lectureDetails: {
      ...state.lectureDetails,
      key: const RequestLoading(),
    }));
    final result =
        await gateway.lecture(courseId, lectureId, cancelToken: cancelToken);
    if (!_isCurrentRequest(requestKey, sequence, generation)) return;
    emit(state.copyWith(lectureDetails: {
      ...state.lectureDetails,
      key: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> loadProgress(String courseId, String lectureId,
      {CancelToken? cancelToken}) async {
    final generation = _generation;
    final key = _lectureKey(courseId, lectureId);
    final requestKey = 'progress:$key';
    final sequence = _beginRequest(requestKey);
    emit(state.copyWith(progress: {
      ...state.progress,
      key: const RequestLoading(),
    }));
    final result = await gateway.lectureProgress(courseId, lectureId,
        cancelToken: cancelToken);
    if (!_isCurrentRequest(requestKey, sequence, generation)) return;
    emit(state.copyWith(progress: {
      ...state.progress,
      key: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> saveProgress(String courseId, String lectureId,
      {required int positionSeconds,
      required int watchedSeconds,
      required bool completed,
      CancelToken? cancelToken}) async {
    final generation = _generation;
    final key = _lectureKey(courseId, lectureId);
    final requestKey = 'save-progress:$key';
    final sequence = _beginRequest(requestKey);
    emit(state.copyWith(progress: {
      ...state.progress,
      key: const RequestLoading(),
    }));
    final result = await gateway.saveLectureProgress(courseId, lectureId,
        positionSeconds: positionSeconds,
        watchedSeconds: watchedSeconds,
        completed: completed,
        cancelToken: cancelToken);
    if (!_isCurrentRequest(requestKey, sequence, generation)) return;
    emit(state.copyWith(progress: {
      ...state.progress,
      key: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> authorizePlayback(String courseId, String lectureId,
      {CancelToken? cancelToken}) async {
    final generation = _generation;
    final key = _lectureKey(courseId, lectureId);
    final requestKey = 'playback:$key';
    final sequence = _beginRequest(requestKey);
    emit(state.copyWith(playback: {
      ...state.playback,
      key: const RequestLoading(),
    }));
    final result = await gateway.authorizePlayback(courseId, lectureId,
        cancelToken: cancelToken);
    if (!_isCurrentRequest(requestKey, sequence, generation)) return;
    emit(state.copyWith(playback: {
      ...state.playback,
      key: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> loadQuiz(String courseId, String lectureId) async {
    final generation = _generation;
    final key = _lectureKey(courseId, lectureId);
    emit(state.copyWith(quizzes: {
      ...state.quizzes,
      key: const RequestLoading(),
    }));
    final result = await gateway.quizQuestions(courseId, lectureId);
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(quizzes: {
      ...state.quizzes,
      key: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> submitQuiz(
      String courseId, String lectureId, Map<String, String> answers) async {
    final generation = _generation;
    final key = _lectureKey(courseId, lectureId);
    emit(state.copyWith(quizResults: {
      ...state.quizResults,
      key: const RequestLoading(),
    }));
    final result = await gateway.submitQuiz(courseId, lectureId, answers);
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(quizResults: {
      ...state.quizResults,
      key: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> loadDiscussion(String courseId, {String? lectureId}) async {
    final generation = _generation;
    final key = _discussionKey(courseId, lectureId);
    emit(state.copyWith(discussions: {
      ...state.discussions,
      key: const RequestLoading(),
    }));
    final result = lectureId == null
        ? await gateway.conversation(courseId)
        : await gateway.lectureAsk(courseId, lectureId);
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(discussions: {
      ...state.discussions,
      key: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> postDiscussion(String courseId, String body,
      {String? lectureId, String? parentId}) async {
    final generation = _generation;
    final key = _discussionKey(courseId, lectureId);
    final result = lectureId == null
        ? await gateway.postConversation(courseId, body, parentId: parentId)
        : await gateway.postAsk(courseId, lectureId, body, parentId: parentId);
    if (isClosed || generation != _generation) return;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(discussions: {
        ...state.discussions,
        key: RequestFailure<ApiPage<ApiDiscussionPostDto>>(failure),
      }));
      return;
    }
    await loadDiscussion(courseId, lectureId: lectureId);
  }

  Future<void> loadNotifications({int page = 1}) async {
    final generation = _generation;
    emit(state.copyWith(notifications: const RequestLoading()));
    final result = await gateway.notifications(page: page);
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(
      notifications: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  Future<void> loadNotification(String id) async {
    final generation = _generation;
    emit(state.copyWith(notificationDetails: {
      ...state.notificationDetails,
      id: const RequestLoading(),
    }));
    final result = await gateway.notification(id);
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(notificationDetails: {
      ...state.notificationDetails,
      id: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> markNotificationRead(String id) async {
    final generation = _generation;
    final result = await gateway.markNotificationRead(id);
    if (isClosed || generation != _generation) return;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(notificationDetails: {
        ...state.notificationDetails,
        id: RequestFailure<ApiNotificationDto>(failure),
      }));
      return;
    }
    await loadNotifications();
    await loadNotification(id);
  }

  Future<void> loadAnnouncements({int page = 1}) async {
    final generation = _generation;
    emit(state.copyWith(announcements: const RequestLoading()));
    final result = await gateway.announcementFeed(page: page);
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(
      announcements: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  Future<void> loadAnnouncement(String id) async {
    final generation = _generation;
    emit(state.copyWith(announcementDetails: {
      ...state.announcementDetails,
      id: const RequestLoading(),
    }));
    final result = await gateway.feedAnnouncement(id);
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(announcementDetails: {
      ...state.announcementDetails,
      id: result.fold(RequestFailure.new, RequestSuccess.new),
    }));
  }

  Future<void> loadDevice() async {
    final generation = _generation;
    emit(state.copyWith(device: const RequestLoading()));
    final result = await gateway.device();
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(
      device: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  Future<void> loadAppVersion(String platform) async {
    final generation = _generation;
    emit(state.copyWith(appVersion: const RequestLoading()));
    final result = await gateway.appVersion(platform);
    if (isClosed || generation != _generation) return;
    emit(state.copyWith(
      appVersion: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  static String lectureKey(String courseId, String lectureId) =>
      _lectureKey(courseId, lectureId);

  static String discussionKey(String courseId, String? lectureId) =>
      _discussionKey(courseId, lectureId);

  static String _lectureKey(String courseId, String lectureId) =>
      '$courseId/$lectureId';
  static String _discussionKey(String courseId, String? lectureId) =>
      '$courseId/${lectureId ?? 'conversation'}';

  Future<Either<Failure, ApiPage<T>>> _loadAllPages<T>(
      FutureEither<ApiPage<T>> Function(int page) load) async {
    final items = <T>[];
    var page = 1;
    var total = 0;
    while (true) {
      final result = await load(page);
      final failure = result.getLeft().toNullable();
      if (failure != null) return left(failure);
      final current = result.getRight().toNullable()!;
      if (current.currentPage != page || current.lastPage < page) {
        return left(const ServerFailure('Invalid API pagination sequence.'));
      }
      if (page == 1) total = current.total;
      items.addAll(current.items);
      if (page == current.lastPage) {
        if (items.length < total) {
          return left(const ServerFailure('API pagination was incomplete.'));
        }
        return right(ApiPage(
          items: items,
          currentPage: 1,
          lastPage: current.lastPage,
          total: current.total,
        ));
      }
      page++;
    }
  }
}
