/// Centralized route path constants for GoRouter.
///
/// Use these variables instead of raw strings throughout the app.
/// Example: `context.go(AppRoutes.onboarding)` instead of `context.go('/')`.
abstract final class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String home = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';

  /// Retained for migration tests and old deep links; no student route exists.
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String verifyEmail = '/verify-email';
  static const String resetPassword = '/reset-password';
  static const String courseDetail = '/course/:id';
  static const String lesson = '/course/:id/lesson/:lesson';
  static const String notifications = '/notifications';
  static const String notificationDetail = '/notifications/:id';
  static const String myLearning = '/my-learning';
  static const String curriculum = '/course/:id/curriculum';
  static const String checkout = '/course/:id/checkout';
  static const String paymentMethod = '/course/:id/payment/method';
  static const String paymentProcessing =
      '/course/:id/payment/processing/:outcome';
  static const String paymentResult = '/course/:id/payment/result';
  static const String quizInstructions = '/course/:id/quiz/instructions';
  static const String quiz = '/course/:id/quiz/questions';
  static const String quizResult = '/course/:id/quiz/result';
  static const String quizReview = '/course/:id/quiz/review';
  static const String myCertificates = '/certificates';
  static const String certificate = '/course/:id/certificate';
  static const String editProfile = '/profile/edit';
  static const String accountSettings = '/profile/settings';
  static const String changePassword = '/profile/change-password';

  /// Voluntary password change from account settings
  /// (`POST /v1/auth/change-password`).
  ///
  /// [changePassword] is the *forced* first-login screen that every account
  /// gate redirects to; this one is the candidate's own choice and can be
  /// dismissed.
  static const String updatePassword = '/profile/update-password';
  static const String completeProfile = '/complete-profile';
  static const String terms = '/legal/terms';
  static const String privacy = '/legal/privacy';
  static const String applicationStatus = '/status/:issue';
  static const String updateRequired = '/update-required';
  static const String about = '/about';
  static const String notificationSettings = '/profile/notifications';
  static const String authRequired = '/auth-required';

  /// Terminal screen for `403 ACCOUNT_SUSPENDED`.
  static const String accountSuspended = '/account/suspended';

  /// Terminal screen for `409 DEVICE_RESET_REQUIRED`.
  static const String deviceLimit = '/account/device-limit';

  /// One level: `GET /v1/levels/{level}` plus the idempotent start call.
  static const String levelDetails = '/academy/levels/:level';

  /// Level completion celebration, reached after the server reports
  /// `status: "completed"` on `GET /v1/levels/{level}/progress`.
  static const String levelCompleted = '/academy/levels/:level/completed';
  static const String learningStats = '/profile/statistics';
  static const String purchaseHistory = '/profile/purchases';
  static const String helpSupport = '/support';
  static const String faq = '/support/faq';
  static const String contactSupport = '/support/contact';
  static const String advancedFilters = '/courses/filters';
  static const String specialties = '/specialties';
  static const String specialtyOverview = '/specialties/:category';
  static const String instructorProfile = '/course/:id/instructor';
  static const String detailedSyllabus = '/course/:id/syllabus';
  static const String courseResources = '/course/:id/resources';
  static const String lessonNotes = '/course/:id/lesson/:lesson/notes';
  static const String bookmarkedLessons = '/study/bookmarked-lessons';
  static const String studyTools = '/study/tools';
  static const String questionBank = '/study/questions';
  static const String practice = '/study/practice/:id';
  static const String practiceResult = '/study/practice/:id/result';
  static const String savedQuestions = '/study/saved-questions';
  static const String wrongAnswers = '/study/wrong-answers';
  static const String flashcards = '/study/flashcards';
  static const String flashcardStudy = '/study/flashcards/:id';
  static const String flashcardResult = '/study/flashcards/:id/result';
  static const String studentDashboard = '/student/dashboard';
  static const String learningGoals = '/student/goals';
  static const String studySchedule = '/student/schedule';
  static const String recentCourses = '/student/recent';
  static const String examCenter = '/student/exams';
  static const String examPerformance = '/student/exams/:id/performance';
  static const String performance = '/student/performance';
  static const String achievements = '/student/achievements';
  static const String courseAnnouncements = '/course/:id/announcements';
  static const String courseDiscussion = '/course/:id/discussion';
  static const String askInstructor = '/course/:id/ask';
  static const String reminderPreferences = '/student/reminders';
  static const String feedback = '/support/feedback';
  static const String candidateWelcome = '/dental/welcome';
  static const String candidateCode = '/dental/code-demo';
  static const String candidateProfile = '/dental/profile';
  static const String candidateProfileReview = '/dental/profile/review';
  static const String documentVerification = '/dental/document';
  static const String dentalScenarios = '/debug/dental-scenarios';
  static const String dentalDashboard = '/dental/dashboard';
  static const String dentalLearningHistory = '/dental/learning-history';
  static const String legacyCatalog = '/debug/legacy-catalog';
  static const String youtubeDemo = '/debug/youtube-demo';
  static const String levelLibrary = '/dental/level/:level';
  static const String dentalModule = '/dental/module/:id';
  static const String dentalLecture = '/dental/module/:module/lecture/:lecture';
  static const String dentalPlayer =
      '/dental/module/:module/lecture/:lecture/player';
  static const String dentalPlayerFullscreen =
      '/dental/module/:module/lecture/:lecture/fullscreen';
  static const String dentalAsk = '/dental/module/:module/lecture/:lecture/ask';
  static const String dentalAskCompose =
      '/dental/module/:module/lecture/:lecture/ask/compose';
  static const String dentalAskDetail =
      '/dental/module/:module/lecture/:lecture/ask/:post';
  static const String deviceInfo = '/dental/device';
  static const String dentalAnnouncements = '/dental/announcements';
  static const String dentalAnnouncementDetail = '/dental/announcements/:id';

  /// Debug-only component gallery.
  static const String uiShowcase = '/debug/ui-showcase';

  // Features built against the proposed API contract.
  static const String firstLoginPassword = '/account/first-password';
  static const String academyProfileSetup = '/account/complete-profile';
  static const String academyLearning = '/learning';
  static const String lectureAttachments =
      '/dental/module/:module/lecture/:lecture/attachments';
  static const String lectureAttachmentViewer =
      '/dental/module/:module/lecture/:lecture/attachments/:attachment';
  static const String lectureComments =
      '/dental/module/:module/lecture/:lecture/comments';
  static const String moduleDiscussions = '/dental/module/:module/discussions';
  static const String moduleDiscussionDetail =
      '/dental/module/:module/discussions/:thread';
  static const String moduleExam = '/dental/module/:module/exam';
  static const String levelExam = '/dental/level-exam/:level';
  static const String candidateAssessment = '/assessments/:assessment';
  static const String candidateAssessmentResult =
      '/assessments/:assessment/attempts/:attempt/result';
  static const String candidateAssessmentReview =
      '/assessments/:assessment/attempts/:attempt/review';
  static const String certificates = '/academy/certificates';
  static const String certificateViewer = '/academy/certificates/:id';
  static const String notificationsInbox = '/academy/notifications';
  static const String deviceChange = '/academy/device-change';
}
