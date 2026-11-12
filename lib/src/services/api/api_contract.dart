/// Proposed endpoint paths. These are client contract proposals only; no
/// backend implementation or response has been verified in this repository.
abstract final class ApiContract {
  static const login = '/v1/auth/login';
  static const logout = '/v1/auth/logout';
  static const initialPassword = '/v1/auth/initial-password';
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
  static const courses = '/v1/courses';
  static const myCourses = '/v1/candidate/courses';
  static const entitlements = '/v1/candidate/entitlements';
  static String course(String id) => '/v1/courses/${Uri.encodeComponent(id)}';
  static String courseProgress(String id) =>
      '/v1/courses/${Uri.encodeComponent(id)}/progress';
  static String lectures(String courseId) => '${course(courseId)}/lectures';
  static String lecture(String courseId, String lectureId) =>
      '${lectures(courseId)}/${Uri.encodeComponent(lectureId)}';
  static String playback(String courseId, String lectureId) =>
      '${lecture(courseId, lectureId)}/playback-authorizations';
  static String lectureProgress(String courseId, String lectureId) =>
      '${lecture(courseId, lectureId)}/progress';
  static String quiz(String courseId, String lectureId) =>
      '${lecture(courseId, lectureId)}/quiz';
  static String quizAttempts(String courseId, String lectureId) =>
      '${quiz(courseId, lectureId)}/attempts';
  static String lectureAsk(String courseId, String lectureId) =>
      '${lecture(courseId, lectureId)}/questions';
  static String conversation(String courseId) =>
      '${course(courseId)}/conversation';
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
  static String askPost(String courseId, String lectureId, String id) =>
      '${lectureAsk(courseId, lectureId)}/${Uri.encodeComponent(id)}';
  static String conversationPost(String courseId, String id) =>
      '${conversation(courseId)}/${Uri.encodeComponent(id)}';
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

  /// Replaces the admin-issued password on first login.
  static const changePassword = '/v1/auth/password';

  /// Learning tree.
  static const myLearning = '/v1/candidate/learning';
  static String levelModules(String levelId) => '${level(levelId)}/modules';
  static String module(String id) => '/v1/modules/${Uri.encodeComponent(id)}';
  static String moduleLectures(String id) => '${module(id)}/lectures';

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
