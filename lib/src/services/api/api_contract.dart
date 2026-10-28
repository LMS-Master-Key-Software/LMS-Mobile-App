/// Proposed endpoint paths. These are client contract proposals only; no
/// backend implementation or response has been verified in this repository.
abstract final class ApiContract {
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
}
