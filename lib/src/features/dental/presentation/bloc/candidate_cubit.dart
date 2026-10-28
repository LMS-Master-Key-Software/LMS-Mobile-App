import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/dental_catalog.dart';
import '../../domain/dental_questions.dart';
import '../../domain/course_entitlement.dart';
import '../../domain/repositories/candidate_backend_repository.dart';
import '../../../../utils/async_state.dart';
import '../../../../utils/failure.dart';

enum VerificationStatus {
  unregistered,
  profileIncomplete,
  notSubmitted,
  uploading,
  pending,
  approved,
  rejected,
  blocked
}

enum DeviceStatus { current, mismatch, resetRequired, restored }

class DentalPost {
  const DentalPost(this.id, this.text, {this.parentId, this.pending = true});
  final String id;
  final String text;
  final String? parentId;
  final bool pending;
}

class CandidateState {
  const CandidateState({
    this.status = VerificationStatus.unregistered,
    this.level,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.education = '',
    this.documentName,
    this.rejectionReason,
    this.device = DeviceStatus.current,
    this.entitlements = const {},
    this.positions = const {},
    this.recentLectures = const [],
    this.completed = const {},
    this.quizAttempts = const {},
    this.quizAnswers = const {},
    this.asks = const {
      'anatomy': [
        DentalPost('sample_anatomy_1',
            'Which landmark helps locate the mental foramen?',
            pending: false),
        DentalPost('sample_anatomy_2',
            'It is often near the mandibular premolars; confirm with clinical assessment and imaging.',
            parentId: 'sample_anatomy_1', pending: false),
      ],
    },
    this.conversations = const {
      'foundations': [
        DentalPost('sample_foundations_1',
            'How do you structure an oral examination for a new patient?',
            pending: false)
      ],
    },
    this.readNotifications = const {},
    this.reportedPosts = const {},
    this.backendRequest = const RequestInitial<CandidateBackendSnapshot>(),
    this.localContentEnabled = true,
  });
  final VerificationStatus status;
  final int? level;
  final String name;
  final String email;
  final String phone;
  final String education;
  final String? documentName;
  final String? rejectionReason;
  final DeviceStatus device;
  final Map<String, CourseEntitlement> entitlements;
  final Map<String, int> positions;
  final List<String> recentLectures;
  final Set<String> completed;
  final Map<String, List<int>> quizAttempts;
  final Map<String, List<int>> quizAnswers;
  final Map<String, List<DentalPost>> asks;
  final Map<String, List<DentalPost>> conversations;
  final Set<String> readNotifications;
  final Map<String, String> reportedPosts;
  final RequestState<CandidateBackendSnapshot> backendRequest;

  /// False for server-hydrated candidates until course/lecture content itself
  /// is backed by the API. Prevents mock DentalCatalog lectures in real mode.
  final bool localContentEnabled;

  bool canBrowseLevel(int requestedLevel) =>
      status == VerificationStatus.approved &&
      level == requestedLevel &&
      device != DeviceStatus.mismatch &&
      device != DeviceStatus.resetRequired;

  CourseEntitlementStatus? entitlementStatus(String courseId,
          {DateTime? now}) =>
      entitlements[courseId]?.effectiveStatus(now ?? DateTime.now());

  bool canAccessCourse(DentalModule module, {DateTime? now}) =>
      localContentEnabled &&
      canBrowseLevel(module.level) &&
      entitlementStatus(module.id, now: now) == CourseEntitlementStatus.active;

  CandidateState copyWith(
          {VerificationStatus? status,
          int? level,
          bool clearLevel = false,
          String? name,
          String? email,
          String? phone,
          String? education,
          String? documentName,
          String? rejectionReason,
          DeviceStatus? device,
          Map<String, CourseEntitlement>? entitlements,
          Map<String, int>? positions,
          List<String>? recentLectures,
          Set<String>? completed,
          Map<String, List<int>>? quizAttempts,
          Map<String, List<int>>? quizAnswers,
          Map<String, List<DentalPost>>? asks,
          Map<String, List<DentalPost>>? conversations,
          Set<String>? readNotifications,
          Map<String, String>? reportedPosts,
          RequestState<CandidateBackendSnapshot>? backendRequest,
          bool? localContentEnabled}) =>
      CandidateState(
        status: status ?? this.status,
        level: clearLevel ? null : level ?? this.level,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        education: education ?? this.education,
        documentName: documentName ?? this.documentName,
        rejectionReason: rejectionReason ?? this.rejectionReason,
        device: device ?? this.device,
        entitlements: entitlements ?? this.entitlements,
        positions: positions ?? this.positions,
        recentLectures: recentLectures ?? this.recentLectures,
        completed: completed ?? this.completed,
        quizAttempts: quizAttempts ?? this.quizAttempts,
        quizAnswers: quizAnswers ?? this.quizAnswers,
        asks: asks ?? this.asks,
        conversations: conversations ?? this.conversations,
        readNotifications: readNotifications ?? this.readNotifications,
        reportedPosts: reportedPosts ?? this.reportedPosts,
        backendRequest: backendRequest ?? this.backendRequest,
        localContentEnabled: localContentEnabled ?? this.localContentEnabled,
      );
}

class CandidateCubit extends Cubit<CandidateState> {
  CandidateCubit({CandidateBackendRepository? backendRepository})
      : _backendRepository = backendRepository,
        super(const CandidateState());
  final CandidateBackendRepository? _backendRepository;
  VerificationStatus? _statusBeforeUpload;
  int _backendGeneration = 0;

  Future<void> refreshFromBackend() async {
    final repository = _backendRepository;
    if (repository == null) return;
    final generation = ++_backendGeneration;
    // Clear previous candidate access before loading another account.
    emit(const CandidateState(
        backendRequest: RequestLoading<CandidateBackendSnapshot>(),
        localContentEnabled: false));
    final result = await repository.loadCandidate();
    if (isClosed || generation != _backendGeneration) return;
    result.fold(
      (failure) => emit(CandidateState(
          backendRequest: RequestFailure<CandidateBackendSnapshot>(failure),
          localContentEnabled: false)),
      _applyBackendSnapshot,
    );
  }

  Future<bool> saveProfileToBackend(
      {required String name,
      required String email,
      required String phone,
      required String education}) async {
    final repository = _backendRepository;
    if (repository == null || email.trim() != state.email) return false;
    final generation = _backendGeneration;
    emit(state.copyWith(
        backendRequest: const RequestLoading<CandidateBackendSnapshot>()));
    final result = await repository.updateProfile(
        name: name, phone: phone, education: education);
    if (isClosed || generation != _backendGeneration) return false;
    return result.fold((failure) {
      emit(state.copyWith(
          backendRequest: RequestFailure<CandidateBackendSnapshot>(failure)));
      return false;
    }, (snapshot) {
      _applyBackendSnapshot(snapshot);
      return state.backendRequest is RequestSuccess<CandidateBackendSnapshot>;
    });
  }

  void _applyBackendSnapshot(CandidateBackendSnapshot snapshot) {
    final status = switch (snapshot.verificationStatus) {
      'profile_incomplete' => VerificationStatus.profileIncomplete,
      'not_submitted' => VerificationStatus.notSubmitted,
      'uploading' => VerificationStatus.uploading,
      'pending' => VerificationStatus.pending,
      'approved' => VerificationStatus.approved,
      'rejected' => VerificationStatus.rejected,
      'blocked' => VerificationStatus.blocked,
      _ => null,
    };
    if (status == null) {
      emit(const CandidateState(
          backendRequest: RequestFailure<CandidateBackendSnapshot>(
              ServerFailure('Unknown verification status.')),
          localContentEnabled: false));
      return;
    }
    emit(CandidateState(
      status: status,
      level: snapshot.assignedLevel,
      name: snapshot.name,
      email: snapshot.email,
      phone: snapshot.phone,
      education: snapshot.education,
      documentName: snapshot.documentName,
      rejectionReason: snapshot.rejectionReason,
      entitlements: snapshot.entitlements,
      backendRequest: RequestSuccess<CandidateBackendSnapshot>(snapshot),
      localContentEnabled: false,
    ));
  }

  void beginDemo(bool acknowledged) {
    if (acknowledged) {
      emit(state.copyWith(status: VerificationStatus.profileIncomplete));
    }
  }

  bool saveProfile(
      {required String name,
      required String email,
      required String phone,
      required String education}) {
    if (state.status == VerificationStatus.unregistered) return false;
    if (name.trim().isEmpty || !email.contains('@')) return false;
    emit(state.copyWith(
        status: state.status == VerificationStatus.approved
            ? VerificationStatus.approved
            : VerificationStatus.notSubmitted,
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        education: education.trim()));
    return true;
  }

  void selectDemoDocument(String name) {
    if (state.status == VerificationStatus.unregistered ||
        state.status == VerificationStatus.profileIncomplete) {
      return;
    }
    emit(state.copyWith(documentName: name));
  }

  void beginUpload() {
    if (state.documentName == null ||
        state.status == VerificationStatus.unregistered ||
        state.status == VerificationStatus.profileIncomplete ||
        state.status == VerificationStatus.uploading ||
        state.status == VerificationStatus.blocked) {
      return;
    }
    _statusBeforeUpload = state.status;
    emit(state.copyWith(status: VerificationStatus.uploading));
  }

  void finishDemoUpload() {
    if (state.status == VerificationStatus.uploading) {
      _statusBeforeUpload = null;
      emit(state.copyWith(status: VerificationStatus.pending));
    }
  }

  void failDemoUpload() {
    if (state.status == VerificationStatus.uploading) {
      emit(state.copyWith(
          status: _statusBeforeUpload ?? VerificationStatus.notSubmitted));
      _statusBeforeUpload = null;
    }
  }

  void cancelDemoUpload() => failDemoUpload();

  void setDemoScenario(VerificationStatus status, {int? level}) {
    // Called only by the debug-only scenario picker.
    _statusBeforeUpload = null;
    final profileChanged = state.status != status || state.level != level;
    emit(state.copyWith(
        status: status,
        level: level,
        clearLevel: level == null,
        entitlements: profileChanged ? const {} : state.entitlements,
        positions: profileChanged ? const {} : state.positions,
        recentLectures: profileChanged ? const [] : state.recentLectures,
        completed: profileChanged ? const {} : state.completed,
        quizAttempts: profileChanged ? const {} : state.quizAttempts,
        quizAnswers: profileChanged ? const {} : state.quizAnswers,
        reportedPosts: profileChanged ? const {} : state.reportedPosts,
        rejectionReason: status == VerificationStatus.rejected
            ? 'The sample document was not readable. Select a clearer demo file.'
            : ''));
  }

  void setDemoDevice(DeviceStatus value) => emit(state.copyWith(device: value));

  /// Debug/demo stand-in for an administrator activating one subscribed course.
  void activateDemoCourse(String courseId,
      {DateTime? activatedAt, DateTime? expiresAt}) {
    final module = DentalCatalog.module(courseId);
    if (module == null ||
        state.status != VerificationStatus.approved ||
        state.level != module.level) {
      return;
    }
    final activation = activatedAt ?? DateTime.now();
    if (expiresAt != null && !expiresAt.isAfter(activation)) return;
    emit(state.copyWith(entitlements: {
      ...state.entitlements,
      courseId: CourseEntitlement(
          courseId: courseId, activatedAt: activation, expiresAt: expiresAt)
    }));
  }

  void setDemoCourseStatus(String courseId, CourseEntitlementStatus status) {
    final entitlement = state.entitlements[courseId];
    if (entitlement == null) return;
    emit(state.copyWith(entitlements: {
      ...state.entitlements,
      courseId: entitlement.copyWith(status: status)
    }));
  }

  bool _canAccessLecture(String id) {
    for (final module in DentalCatalog.modules) {
      if (module.lectures.any((lecture) => lecture.id == id)) {
        return state.canAccessCourse(module);
      }
    }
    return false;
  }

  void savePosition(String lectureId, int seconds) {
    if (!_canAccessLecture(lectureId)) return;
    emit(state.copyWith(positions: {
      ...state.positions,
      lectureId: seconds.clamp(0, 3600)
    }, recentLectures: [
      lectureId,
      ...state.recentLectures.where((id) => id != lectureId)
    ]));
  }

  void markLectureViewed(String lectureId) {
    if (!_canAccessLecture(lectureId)) return;
    emit(state.copyWith(recentLectures: [
      lectureId,
      ...state.recentLectures.where((id) => id != lectureId)
    ]));
  }

  void completeLecture(String lectureId) {
    if (!_canAccessLecture(lectureId)) return;
    emit(state.copyWith(completed: {
      ...state.completed,
      lectureId
    }, recentLectures: [
      lectureId,
      ...state.recentLectures.where((id) => id != lectureId)
    ]));
  }

  void submitQuiz(String lectureId, List<int> answers) {
    if (!_canAccessLecture(lectureId)) return;
    final questions = DentalQuestions.forLecture(lectureId);
    if (answers.length != questions.length) return;
    var score = 0;
    for (final (index, question) in questions.indexed) {
      if (answers[index] < 0 || answers[index] >= question.options.length) {
        return;
      }
      if (answers[index] == question.correct) score++;
    }
    emit(state.copyWith(quizAttempts: {
      ...state.quizAttempts,
      lectureId: [...?state.quizAttempts[lectureId], score]
    }, quizAnswers: {
      ...state.quizAnswers,
      lectureId: List.of(answers)
    }));
  }

  bool ask(String lectureId, String text, {String? parentId}) {
    if (!_canAccessLecture(lectureId) || text.trim().isEmpty) return false;
    final posts = state.asks[lectureId] ?? [];
    if (parentId != null && !posts.any((post) => post.id == parentId)) {
      return false;
    }
    final post = DentalPost('${lectureId}_${posts.length + 1}', text.trim(),
        parentId: parentId);
    emit(state.copyWith(asks: {
      ...state.asks,
      lectureId: [...posts, post]
    }));
    return true;
  }

  bool message(String moduleId, String text, {String? parentId}) {
    final module = DentalCatalog.module(moduleId);
    if (module == null ||
        !state.canAccessCourse(module) ||
        text.trim().isEmpty) {
      return false;
    }
    final posts = state.conversations[moduleId] ?? [];
    if (parentId != null && !posts.any((post) => post.id == parentId)) {
      return false;
    }
    final post = DentalPost('${moduleId}_${posts.length + 1}', text.trim(),
        parentId: parentId);
    emit(state.copyWith(conversations: {
      ...state.conversations,
      moduleId: [...posts, post]
    }));
    return true;
  }

  bool reportAsk(String lectureId, String postId, String reason) {
    if (!_canAccessLecture(lectureId) || reason.trim().isEmpty) return false;
    if (!(state.asks[lectureId] ?? []).any((post) => post.id == postId)) {
      return false;
    }
    emit(state.copyWith(reportedPosts: {
      ...state.reportedPosts,
      'ask:$lectureId:$postId': reason.trim(),
    }));
    return true;
  }

  bool reportCourseMessage(String moduleId, String postId, String reason) {
    final module = DentalCatalog.module(moduleId);
    if (module == null ||
        !state.canAccessCourse(module) ||
        reason.trim().isEmpty ||
        !(state.conversations[moduleId] ?? [])
            .any((post) => post.id == postId)) {
      return false;
    }
    emit(state.copyWith(reportedPosts: {
      ...state.reportedPosts,
      'course:$moduleId:$postId': reason.trim(),
    }));
    return true;
  }

  void reset() {
    _backendGeneration++;
    _statusBeforeUpload = null;
    emit(const CandidateState());
  }

  void markNotificationRead(String id) =>
      emit(state.copyWith(readNotifications: {...state.readNotifications, id}));
}
