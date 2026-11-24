/// Endpoint paths.
///
/// The 20 paths the Laravel API serves today are marked DELIVERED below.
/// Everything else is a client-side proposal kept for the screens that are
/// still behind `DeliveredFeatures.undeliveredVisible`; those paths 404.
abstract final class ApiContract {
  static const login = '/v1/auth/login';
  static const logout = '/v1/auth/logout';
  static const initialPassword = '/v1/auth/initial-password';

  /// `POST /v1/auth/change-password` — the candidate changing their own
  /// password whenever they like.
  ///
  /// Distinct from [initialPassword]: that one replaces the admin-issued
  /// password and is forced before anything else works. This one is voluntary,
  /// reached from account settings, and rotates the bearer token — the response
  /// carries a new one that must be adopted or every later call is rejected.
  static const changePassword = '/v1/auth/change-password';
  static const me = '/v1/me';

  static final RegExp _resourceIdPattern =
      RegExp(r'^[A-Za-z0-9][A-Za-z0-9._~-]{0,127}$');

  static bool isValidResourceId(String value) =>
      _resourceIdPattern.hasMatch(value);

  static const profile = '/v1/candidate/profile';
  static const session = '/v1/candidate/sessions/current';
  static const settings = '/v1/candidate/settings';
  static const document = '/v1/candidate/verification/document';
  static const verification = '/v1/candidate/verification';
  static const levels = '/v1/levels';
  static String level(String id) => '$levels/${Uri.encodeComponent(id)}';
  static const myLevels = '/v1/my-levels';

  /// `POST /v1/levels/{level}/start` — idempotent; pins the release and
  /// returns `200 OK` (never `201`) with the same progress on every call.
  static String levelStart(String id) => '${level(id)}/start';

  /// `GET /v1/levels/{level}/progress` — `data: null` means "not started".
  static String levelProgress(String id) => '${level(id)}/progress';

  /// `GET /v1/lectures/{lecture}/asks?page={n}` lists the lecture's asks —
  /// 20 per page, newest first — and `POST` to the same path creates one.
  ///
  /// The POST is rate-limited to 10 requests per minute per user, which comes
  /// back as `429 Too Many Attempts.` with `Retry-After`.
  static String lectureAsks(String lectureId) =>
      '${lectureById(lectureId)}/asks';
  static const courses = '/v1/courses';
  static const myCourses = '/v1/candidate/courses';
  static const entitlements = '/v1/candidate/entitlements';
  static String course(String id) => '/v1/courses/${Uri.encodeComponent(id)}';
  static String courseProgress(String id) =>
      '/v1/courses/${Uri.encodeComponent(id)}/progress';
  static String lectures(String courseId) => '${course(courseId)}/lectures';
  static String lecture(String courseId, String lectureId) =>
      '${lectures(courseId)}/${Uri.encodeComponent(lectureId)}';
  static String lectureProgress(String courseId, String lectureId) =>
      '${lecture(courseId, lectureId)}/progress';
  static String quiz(String courseId, String lectureId) =>
      '${lecture(courseId, lectureId)}/quiz';
  static String quizAttempts(String courseId, String lectureId) =>
      '${quiz(courseId, lectureId)}/attempts';
  static String announcements(String courseId) =>
      '${course(courseId)}/announcements';
  static String announcement(String courseId, String id) =>
      '${announcements(courseId)}/${Uri.encodeComponent(id)}';
  static const notifications = '/v1/candidate/notifications';
  static const announcementFeed = '/v1/candidate/announcements';
  static String feedAnnouncement(String id) =>
      '$announcementFeed/${Uri.encodeComponent(id)}';
  static const notificationPreferences =
      '/v1/candidate/notification-preferences';
  static String notification(String id) =>
      '$notifications/${Uri.encodeComponent(id)}';
  static String quizAttempt(String courseId, String lectureId, String id) =>
      '${quizAttempts(courseId, lectureId)}/${Uri.encodeComponent(id)}';
  static const pushTokens = '/v1/candidate/push-tokens';
  static const device = '/v1/candidate/device';
  static const deviceReset = '/v1/candidate/device-reset-requests';
  static const support = '/v1/candidate/support-requests';
  static const account = '/v1/candidate/account';
  static const appVersion = '/v1/app/version';

  // ───────────────────────── PROPOSED (not yet on the server) ────────────────
  // Everything below is a client-side proposal. The mock implementations serve
  // fixtures shaped exactly like these contracts; see
  // docs/API_CONTRACT_FOR_LARAVEL.md.

  /// Account flags that gate the first-login flow.
  static const accountFlags = '/v1/candidate/account-flags';


  /// Learning tree.
  @Deprecated('Use ApiContract.myLevels; /v1/my-levels is authoritative.')
  static const myLearning = myLevels;
  static String levelModules(String levelId) => '${level(levelId)}/modules';
  static String module(String id) => '/v1/modules/${Uri.encodeComponent(id)}';
  static String moduleLectures(String id) => '${module(id)}/lectures';
  static String lectureById(String id) =>
      '/v1/lectures/${Uri.encodeComponent(id)}';
  static String resourceDownload(String id) =>
      '/v1/resources/${Uri.encodeComponent(id)}/download';

  /// Lecture PDF attachments.
  static String lectureAttachments(String courseId, String lectureId) =>
      '${lecture(courseId, lectureId)}/attachments';
  static String lectureAttachmentView(
          String courseId, String lectureId, String attachmentId) =>
      '${lectureAttachments(courseId, lectureId)}/'
      '${Uri.encodeComponent(attachmentId)}/view-url';

  /// Comments. [scope] is `lectures`, `modules` or `courses`.
  static String comments(String scope, String id) =>
      '/v1/$scope/${Uri.encodeComponent(id)}/comments';
  static String comment(String scope, String id, String commentId) =>
      '${comments(scope, id)}/${Uri.encodeComponent(commentId)}';
  static String commentReplies(String scope, String id, String commentId) =>
      '${comment(scope, id, commentId)}/replies';

  /// Module discussions, separate from comments.
  static String discussions(String moduleId) =>
      '${module(moduleId)}/discussions';
  static String discussion(String moduleId, String id) =>
      '${discussions(moduleId)}/${Uri.encodeComponent(id)}';
  static String discussionReplies(String moduleId, String id) =>
      '${discussion(moduleId, id)}/replies';

  /// Legacy scoped assessment contract, retained for debug fixtures only.
  /// [scope] is `lectures`, `modules` or `levels`.
  static String scopedAssessment(String scope, String id) =>
      '/v1/$scope/${Uri.encodeComponent(id)}/assessment';
  static String assessmentEligibility(String scope, String id) =>
      '${scopedAssessment(scope, id)}/eligibility';
  static String assessmentQuestions(String scope, String id) =>
      '${scopedAssessment(scope, id)}/questions';
  static String scopedAssessmentAttempts(String scope, String id) =>
      '${scopedAssessment(scope, id)}/attempts';
  static String assessmentAttempt(String scope, String id, String attemptId) =>
      '${scopedAssessmentAttempts(scope, id)}/${Uri.encodeComponent(attemptId)}';

  /// Candidate assessment attempt lifecycle.
  static String assessment(String assessmentId) =>
      '/v1/assessments/${Uri.encodeComponent(assessmentId)}';
  static String assessmentAttempts(String assessmentId) =>
      '${assessment(assessmentId)}/attempts';
  static String attempt(String attemptId) =>
      '/v1/attempts/${Uri.encodeComponent(attemptId)}';
  static String attemptAnswer(String attemptId, int questionId) =>
      '${attempt(attemptId)}/answers/$questionId';
  static String attemptSubmit(String attemptId) =>
      '${attempt(attemptId)}/submit';
  static String attemptResult(String attemptId) =>
      '${attempt(attemptId)}/result';
  static String attemptReview(String attemptId) =>
      '${attempt(attemptId)}/review';

  /// Certificates.
  static const certificates = '/v1/candidate/certificates';
  static String certificate(String id) =>
      '$certificates/${Uri.encodeComponent(id)}';
  static String certificateFile(String id) => '${certificate(id)}/file-url';

  /// Notifications.
  static const notificationsUnreadCount = '$notifications/unread-count';
  static const notificationsReadAll = '$notifications/read-all';

  /// Device change requests and the active session.
  static const deviceChangeRequests = '/v1/candidate/device-change-requests';
  static String deviceChangeRequest(String id) =>
      '$deviceChangeRequests/${Uri.encodeComponent(id)}';
}
