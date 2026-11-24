import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:cources/src/middleware/app_route_observer.dart';
import 'package:cources/src/routing/global_navigator.dart';
import 'package:cources/src/routing/app_routes.dart';

import 'package:cources/src/features/auth/presentation/screens/login_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/change_password_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/update_password_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/complete_profile_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/legal_document_screen.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_gate.dart';

import 'package:cources/src/features/home/presentation/screens/home_page.dart';
import 'package:cources/src/features/courses/presentation/screens/course_detail_screen.dart';
import 'package:cources/src/features/home/presentation/screens/notifications_screen.dart';
import 'package:cources/src/features/onboarding/presentation/screens/onboarding_page.dart';
import 'package:cources/src/features/splash/presentation/screens/splash_screen.dart';
import 'package:cources/src/features/learning/presentation/screens/checkout_screens.dart';
import 'package:cources/src/features/learning/presentation/screens/learning_screens.dart';
import 'package:cources/src/features/learning/presentation/screens/quiz_screens.dart';
import 'package:cources/src/features/learning/presentation/screens/certificate_screens.dart';
import 'package:cources/src/features/profile/presentation/screens/profile_screens.dart';
import 'package:cources/src/features/profile/presentation/screens/account_extension_screens.dart';
import 'package:cources/src/features/app_status/presentation/screens/app_status_screens.dart';
import 'package:cources/src/features/courses/presentation/screens/advanced_filters_screen.dart';
import 'package:cources/src/features/study/presentation/screens/course_extensions_screen.dart';
import 'package:cources/src/features/study/presentation/screens/study_tools_screen.dart';
import 'package:cources/src/features/study/presentation/screens/student_hub_screen.dart';
import 'package:cources/src/features/study/presentation/screens/community_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/candidate_screens.dart';
import 'package:cources/src/features/dental/presentation/screens/level_screens.dart';
import 'package:cources/src/features/dental/presentation/screens/lecture_screens.dart';
import 'package:cources/src/features/dental/presentation/screens/dental_community_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/dental_account_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/youtube_demo_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/account_setup_screens.dart';
import 'package:cources/src/features/dental/presentation/screens/my_learning_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/attachment_screens.dart';
import 'package:cources/src/features/dental/presentation/screens/comments_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/module_discussions_screen.dart';
import 'package:cources/src/features/dental/presentation/bloc/lecture_ask_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/module_details_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/lecture_details_cubit.dart';
import 'package:cources/src/features/dental/presentation/screens/assessment_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/certificates_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/notifications_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/device_change_screen.dart';
import 'package:cources/src/features/assessments/domain/repositories/assessment_repository.dart';
import 'package:cources/src/features/assessments/domain/usecases/assessment_usecases.dart';
import 'package:cources/src/features/assessments/presentation/bloc/assessment_result_cubit.dart';
import 'package:cources/src/features/assessments/presentation/bloc/assessment_review_cubit.dart';
import 'package:cources/src/features/assessments/presentation/bloc/assessment_run_cubit.dart';
import 'package:cources/src/features/assessments/presentation/screens/assessment_result_screen.dart';
import 'package:cources/src/features/assessments/presentation/screens/assessment_review_screen.dart';
import 'package:cources/src/features/assessments/presentation/screens/assessment_screen.dart'
    as candidate;
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/config/delivered_features.dart';
import 'package:cources/src/features/dental/domain/video_provider_config.dart';

import 'package:cources/src/features/app_status/presentation/screens/account_blocked_screens.dart';
import 'package:cources/src/features/dental/presentation/screens/level_completion_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/level_details_screen.dart';
import 'package:cources/src/features/dental/presentation/bloc/level_details_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/level_progress_cubit.dart';
import 'package:cources/src/features/dental/domain/repositories/academy_repositories.dart';
import 'package:cources/src/shared/widgets/ui/ui_showcase_screen.dart';
import 'package:flutter/foundation.dart';

Page<void> _launchTransition(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Scopes a [LectureAskCubit] to one lecture Q&A screen. The cubit holds the
/// questions of a single lecture, so it is created per route, not app-wide.
Widget _withLectureAsk(BuildContext context, Widget child) =>
    BlocProvider<LectureAskCubit>(
      create: (context) => LectureAskCubit(context.read<LectureAskRepository>()),
      child: child,
    );

Widget _protected(GoRouterState state, Widget child) => AuthGate(
      location: state.uri.toString(),
      child: child,
    );

/// A destination that plays lecture video. Guests reach the rest of the app,
/// but playback needs a real session, so these routes refuse guest mode.
Widget _videoProtected(GoRouterState state, Widget child) => AuthGate(
      location: state.uri.toString(),
      allowGuest: false,
      child: child,
    );

/// Keeps the legacy marketplace/study mock routes out of release builds.
/// Candidate Dental routes remain available and enforce their own gates.
String? releaseLegacyRouteRedirect(String path, {required bool debugBuild}) {
  if (debugBuild) return null;
  final legacy = path.startsWith('/course/') ||
      path == AppRoutes.myCertificates ||
      path == AppRoutes.advancedFilters ||
      path.startsWith('/specialties') ||
      path.startsWith('/study/') ||
      path.startsWith('/student/') ||
      path == AppRoutes.learningStats ||
      path == AppRoutes.purchaseHistory ||
      path == AppRoutes.feedback;
  return legacy
      ? AppRoutes.applicationStatus.replaceFirst(':issue', 'maintenance')
      : null;
}

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: AppRoutes.splash,
  observers: <NavigatorObserver>[AppRouteObserver()],
  errorBuilder: (context, state) => const UnknownRouteScreen(),
  redirect: (context, state) =>
      releaseLegacyRouteRedirect(state.uri.path, debugBuild: kDebugMode),
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.splash,
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: AppRoutes.onboarding,
      name: 'onboarding',
      pageBuilder: (context, state) => _launchTransition(
        state,
        OnboardingPage(
          replay: state.uri.queryParameters['replay'] == '1',
          returnTo: state.uri.queryParameters['from'],
        ),
      ),
    ),
    GoRoute(
      path: AppRoutes.login,
      name: 'login',
      pageBuilder: (context, state) =>
          _launchTransition(state, const LoginScreen()),
    ),
    GoRoute(
      path: AppRoutes.forgotPassword,
      name: 'forgotPassword',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: AppRoutes.verifyEmail,
      name: 'verifyEmail',
      builder: (context, state) => VerifyEmailScreen(
        email: state.uri.queryParameters['email'] ?? '',
        token: state.uri.queryParameters['token'],
        returnTo: state.uri.queryParameters['from'],
      ),
    ),
    GoRoute(
      path: AppRoutes.resetPassword,
      name: 'resetPassword',
      builder: (context, state) => ResetPasswordScreen(
        email: state.uri.queryParameters['email'] ?? '',
        token: state.uri.queryParameters['token'] ?? '',
        returnTo: state.uri.queryParameters['from'],
      ),
    ),
    GoRoute(
      path: AppRoutes.home,
      name: 'home',
      builder: (context, state) => AuthGate(
        location: state.uri.toString(),
        child: const HomePage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.courseDetail,
      name: 'courseDetail',
      builder: (context, state) =>
          CourseDetailScreen(courseId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: AppRoutes.lesson,
      name: 'lesson',
      builder: (context, state) => LearningLessonScreen(
        courseId: state.pathParameters['id']!,
        lesson: int.tryParse(state.pathParameters['lesson'] ?? '') ?? 1,
      ),
    ),
    GoRoute(
      path: AppRoutes.notifications,
      name: 'notifications',
      builder: (context, state) =>
          _protected(state, const NotificationsScreen()),
    ),
    GoRoute(
        path: AppRoutes.notificationDetail,
        name: 'notificationDetail',
        builder: (context, state) => _protected(
            state, NotificationDetailScreen(id: state.pathParameters['id']!))),
    GoRoute(
        path: AppRoutes.myLearning,
        name: 'myLearning',
        redirect: (context, state) => '${AppRoutes.home}?tab=learning'),
    GoRoute(
        path: AppRoutes.curriculum,
        name: 'curriculum',
        builder: (context, state) =>
            CurriculumScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.checkout,
        name: 'checkout',
        builder: (context, state) =>
            CheckoutScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.paymentMethod,
        name: 'paymentMethod',
        builder: (context, state) =>
            PaymentMethodScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.paymentProcessing,
        name: 'paymentProcessing',
        builder: (context, state) => PaymentProcessingScreen(
            courseId: state.pathParameters['id']!,
            outcome: state.pathParameters['outcome']!)),
    GoRoute(
        path: AppRoutes.paymentResult,
        name: 'paymentResult',
        builder: (context, state) =>
            PaymentResultScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.quizInstructions,
        name: 'quizInstructions',
        builder: (context, state) =>
            QuizInstructionsScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.quiz,
        name: 'quiz',
        builder: (context, state) =>
            QuizScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.quizResult,
        name: 'quizResult',
        builder: (context, state) =>
            QuizResultScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.quizReview,
        name: 'quizReview',
        builder: (context, state) =>
            QuizReviewScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.myCertificates,
        name: 'myCertificates',
        builder: (context, state) => AuthGate(
              location: state.uri.toString(),
              child: const MyCertificatesScreen(),
            )),
    GoRoute(
        path: AppRoutes.certificate,
        name: 'certificate',
        builder: (context, state) => AuthGate(
              location: state.uri.toString(),
              child: CertificateScreen(courseId: state.pathParameters['id']!),
            )),
    GoRoute(
        path: AppRoutes.editProfile,
        name: 'editProfile',
        builder: (context, state) => AuthGate(
              location: state.uri.toString(),
              child: const EditProfileScreen(),
            )),
    GoRoute(
        path: AppRoutes.accountSettings,
        name: 'accountSettings',
        builder: (context, state) => AuthGate(
              location: state.uri.toString(),
              child: const AccountSettingsScreen(),
            )),
    GoRoute(
        path: AppRoutes.updatePassword,
        name: 'updatePassword',
        builder: (context, state) => AuthGate(
              location: state.uri.toString(),
              child: const UpdatePasswordScreen(),
            )),
    GoRoute(
        path: AppRoutes.changePassword,
        name: 'changePassword',
        builder: (context, state) => AuthGate(
              location: state.uri.toString(),
              checkAccountState: false,
              child: const ChangePasswordScreen(),
            )),
    GoRoute(
        path: AppRoutes.completeProfile,
        name: 'completeProfile',
        builder: (context, state) => AuthGate(
              location: state.uri.toString(),
              checkAccountState: false,
              child: const CompleteProfileScreen(),
            )),
    GoRoute(
        path: AppRoutes.terms,
        name: 'terms',
        builder: (context, state) => const LegalDocumentScreen(
              document: LegalDocument.terms,
            )),
    GoRoute(
        path: AppRoutes.privacy,
        name: 'privacy',
        builder: (context, state) => const LegalDocumentScreen(
              document: LegalDocument.privacy,
            )),
    GoRoute(
        path: AppRoutes.applicationStatus,
        name: 'applicationStatus',
        builder: (context, state) => ApplicationStatusScreen(
              issue: ApplicationIssue.values.firstWhere(
                (issue) => issue.name == state.pathParameters['issue'],
                orElse: () => ApplicationIssue.server,
              ),
            )),
    GoRoute(
        path: AppRoutes.updateRequired,
        name: 'updateRequired',
        builder: (context, state) => UpdateRequiredScreen(
              mandatory: state.uri.queryParameters['mandatory'] == '1',
            )),
    GoRoute(
        path: AppRoutes.about,
        name: 'about',
        builder: (context, state) => const AboutAcademyScreen()),
    GoRoute(
        path: AppRoutes.notificationSettings,
        name: 'notificationSettings',
        builder: (context, state) => AuthGate(
              location: state.uri.toString(),
              child: const NotificationSettingsScreen(),
            )),
    GoRoute(
        path: AppRoutes.authRequired,
        name: 'authRequired',
        builder: (context, state) => const AuthRequiredScreen()),
    // Terminal account states. Both clear or invalidate the session, so they
    // are intentionally outside AuthGate: the gate would bounce back to login
    // and the candidate would never read the reason.
    GoRoute(
        path: AppRoutes.accountSuspended,
        name: 'accountSuspended',
        builder: (context, state) => AccountSuspendedScreen(
              reason: state.uri.queryParameters['reason'],
            )),
    GoRoute(
        path: AppRoutes.deviceLimit,
        name: 'deviceLimit',
        builder: (context, state) => DeviceLimitScreen(
              reason: state.uri.queryParameters['reason'],
            )),
    GoRoute(
        path: AppRoutes.levelDetails,
        name: 'levelDetails',
        builder: (context, state) => _protected(
              state,
              MultiBlocProvider(
                providers: [
                  BlocProvider<LevelDetailsCubit>(
                    create: (context) => LevelDetailsCubit(
                      context.read<LearningCatalogRepository>(),
                    ),
                  ),
                  BlocProvider<LevelProgressCubit>(
                    create: (context) => LevelProgressCubit(
                      context.read<LearningCatalogRepository>(),
                    ),
                  ),
                ],
                child: LevelDetailsScreen(
                  levelId: state.pathParameters['level']!,
                ),
              ),
            )),
    GoRoute(
        path: AppRoutes.levelCompleted,
        name: 'levelCompleted',
        builder: (context, state) => _protected(
              state,
              BlocProvider<LevelProgressCubit>(
                create: (context) => LevelProgressCubit(
                  context.read<LearningCatalogRepository>(),
                ),
                child: LevelCompletionScreen(
                  levelId: state.pathParameters['level']!,
                  levelTitle: state.uri.queryParameters['title'],
                ),
              ),
            )),
    GoRoute(
        path: AppRoutes.learningStats,
        name: 'learningStats',
        builder: (context, state) => AuthGate(
              location: state.uri.toString(),
              child: const LearningStatsScreen(),
            )),
    GoRoute(
        path: AppRoutes.purchaseHistory,
        name: 'purchaseHistory',
        builder: (context, state) => AuthGate(
              location: state.uri.toString(),
              child: const PurchaseHistoryScreen(),
            )),
    GoRoute(
        path: AppRoutes.helpSupport,
        name: 'helpSupport',
        builder: (context, state) => const HelpSupportScreen()),
    GoRoute(
        path: AppRoutes.faq,
        name: 'faq',
        builder: (context, state) => const FaqScreen()),
    GoRoute(
        path: AppRoutes.contactSupport,
        name: 'contactSupport',
        builder: (context, state) => ContactSupportScreen(
              deletionRequest: state.uri.queryParameters['topic'] == 'deletion',
              deviceResetRequest:
                  state.uri.queryParameters['topic'] == 'device-reset',
            )),
    GoRoute(
        path: AppRoutes.advancedFilters,
        name: 'advancedFilters',
        builder: (context, state) => const AdvancedFiltersScreen()),
    GoRoute(
        path: AppRoutes.specialties,
        name: 'specialties',
        builder: (context, state) => const SpecialtyExploreScreen()),
    GoRoute(
        path: AppRoutes.specialtyOverview,
        name: 'specialtyOverview',
        builder: (context, state) => SpecialtyOverviewScreen(
            category: state.pathParameters['category']!)),
    GoRoute(
        path: AppRoutes.instructorProfile,
        name: 'instructorProfile',
        builder: (context, state) =>
            InstructorProfileScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.detailedSyllabus,
        name: 'detailedSyllabus',
        builder: (context, state) =>
            DetailedSyllabusScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.courseResources,
        name: 'courseResources',
        builder: (context, state) =>
            CourseResourcesScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.lessonNotes,
        name: 'lessonNotes',
        builder: (context, state) => LessonNotesScreen(
            courseId: state.pathParameters['id']!,
            lesson: int.tryParse(state.pathParameters['lesson'] ?? '') ?? 1)),
    GoRoute(
        path: AppRoutes.bookmarkedLessons,
        name: 'bookmarkedLessons',
        builder: (context, state) => const BookmarkedLessonsScreen()),
    GoRoute(
        path: AppRoutes.studyTools,
        name: 'studyTools',
        builder: (context, state) => const StudyToolsScreen()),
    GoRoute(
        path: AppRoutes.questionBank,
        name: 'questionBank',
        builder: (context, state) => const QuestionBankScreen()),
    GoRoute(
        path: AppRoutes.practice,
        name: 'practice',
        builder: (context, state) =>
            PracticeScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.practiceResult,
        name: 'practiceResult',
        builder: (context, state) =>
            PracticeResultScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.savedQuestions,
        name: 'savedQuestions',
        builder: (context, state) => const QuestionListScreen(wrong: false)),
    GoRoute(
        path: AppRoutes.wrongAnswers,
        name: 'wrongAnswers',
        builder: (context, state) => const QuestionListScreen(wrong: true)),
    GoRoute(
        path: AppRoutes.flashcards,
        name: 'flashcards',
        builder: (context, state) => const FlashcardDecksScreen()),
    GoRoute(
        path: AppRoutes.flashcardStudy,
        name: 'flashcardStudy',
        builder: (context, state) =>
            FlashcardStudyScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.flashcardResult,
        name: 'flashcardResult',
        builder: (context, state) =>
            FlashcardResultScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.studentDashboard,
        name: 'studentDashboard',
        builder: (context, state) => const StudentDashboardScreen()),
    GoRoute(
        path: AppRoutes.learningGoals,
        name: 'learningGoals',
        builder: (context, state) => const LearningGoalsScreen()),
    GoRoute(
        path: AppRoutes.studySchedule,
        name: 'studySchedule',
        builder: (context, state) => const StudyScheduleScreen()),
    GoRoute(
        path: AppRoutes.recentCourses,
        name: 'recentCourses',
        builder: (context, state) => const RecentCoursesScreen()),
    GoRoute(
        path: AppRoutes.examCenter,
        name: 'examCenter',
        builder: (context, state) => const ExamCenterScreen()),
    GoRoute(
        path: AppRoutes.examPerformance,
        name: 'examPerformance',
        builder: (context, state) =>
            ExamPerformanceScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.performance,
        name: 'performance',
        builder: (context, state) => const OverallPerformanceScreen()),
    GoRoute(
        path: AppRoutes.achievements,
        name: 'achievements',
        builder: (context, state) => const AchievementsScreen()),
    GoRoute(
        path: AppRoutes.courseAnnouncements,
        name: 'courseAnnouncements',
        builder: (context, state) =>
            CourseAnnouncementsScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.courseDiscussion,
        name: 'courseDiscussion',
        builder: (context, state) =>
            CourseDiscussionScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.askInstructor,
        name: 'askInstructor',
        builder: (context, state) =>
            AskInstructorScreen(courseId: state.pathParameters['id']!)),
    GoRoute(
        path: AppRoutes.feedback,
        name: 'feedback',
        builder: (context, state) => const FeedbackScreen()),
    GoRoute(
        path: AppRoutes.candidateWelcome,
        name: 'candidateWelcome',
        builder: (context, state) => const CandidateWelcomeScreen()),
    if (kDebugMode)
      GoRoute(
          path: AppRoutes.candidateCode,
          name: 'candidateCode',
          builder: (context, state) => const CandidateCodeScreen()),
    if (kDebugMode)
      GoRoute(
          path: AppRoutes.candidateProfile,
          name: 'candidateProfile',
          builder: (context, state) => const CandidateProfileScreen()),
    if (kDebugMode)
      GoRoute(
          path: AppRoutes.candidateProfileReview,
          name: 'candidateProfileReview',
          builder: (context, state) => const CandidateProfileReviewScreen()),
    GoRoute(
        path: AppRoutes.dentalDashboard,
        name: 'dentalDashboard',
        builder: (context, state) =>
            _protected(state, const DentalDashboardScreen())),
    if (kDebugMode)
      GoRoute(
          path: AppRoutes.dentalLearningHistory,
          name: 'dentalLearningHistory',
          builder: (context, state) => const DentalLearningHistoryScreen()),
    GoRoute(
        path: AppRoutes.levelLibrary,
        name: 'levelLibrary',
        builder: (context, state) => _protected(
            state,
            LevelLibraryScreen(
                level:
                    int.tryParse(state.pathParameters['level'] ?? '') ?? 0))),
    GoRoute(
        path: AppRoutes.dentalModule,
        name: 'dentalModule',
        builder: (context, state) => _protected(
            state,
            BlocProvider<ModuleDetailsCubit>(
              create: (context) => ModuleDetailsCubit(
                context.read<LearningCatalogRepository>(),
              ),
              child: DentalModuleScreen(
                moduleId: state.pathParameters['id']!,
                levelId: state.uri.queryParameters['level'],
              ),
            ))),
    GoRoute(
        path: AppRoutes.dentalLecture,
        name: 'dentalLecture',
        builder: (context, state) => _videoProtected(
              state,
              BlocProvider<LectureDetailsCubit>(
                create: (context) => LectureDetailsCubit(
                  context.read<LearningCatalogRepository>(),
                ),
                child: DentalLectureScreen(
                  moduleId: state.pathParameters['module']!,
                  lectureId: state.pathParameters['lecture']!,
                  levelId: state.uri.queryParameters['level'],
                ),
              ),
            )),
    GoRoute(
        path: AppRoutes.dentalPlayer,
        name: 'dentalPlayer',
        builder: (context, state) => _videoProtected(
              state,
              DentalPlayerScreen(
                moduleId: state.pathParameters['module']!,
                lectureId: state.pathParameters['lecture']!,
              ),
            )),
    GoRoute(
        path: AppRoutes.dentalPlayerFullscreen,
        name: 'dentalPlayerFullscreen',
        builder: (context, state) => _videoProtected(
              state,
              DentalPlayerScreen(
                moduleId: state.pathParameters['module']!,
                lectureId: state.pathParameters['lecture']!,
                fullscreen: true,
              ),
            )),
    GoRoute(
        path: AppRoutes.dentalAsk,
        name: 'dentalAsk',
        builder: (context, state) => _protected(
            state,
            _withLectureAsk(
              context,
              DentalAskScreen(
                  moduleId: state.pathParameters['module']!,
                  lectureId: state.pathParameters['lecture']!),
            ))),
    GoRoute(
        path: AppRoutes.dentalAskCompose,
        name: 'dentalAskCompose',
        builder: (context, state) => _protected(
            state,
            _withLectureAsk(
              context,
              DentalAskComposeScreen(
                  moduleId: state.pathParameters['module']!,
                  lectureId: state.pathParameters['lecture']!,
                  replyTo: state.uri.queryParameters['reply']),
            ))),
    GoRoute(
        path: AppRoutes.dentalAskDetail,
        name: 'dentalAskDetail',
        builder: (context, state) => _protected(
            state,
            _withLectureAsk(
              context,
              DentalAskDetailScreen(
                  moduleId: state.pathParameters['module']!,
                  lectureId: state.pathParameters['lecture']!,
                  postId: state.pathParameters['post']!),
            ))),
    GoRoute(
        path: AppRoutes.deviceInfo,
        name: 'deviceInfo',
        builder: (context, state) => const DeviceInfoScreen()),
    // ── Features built against the proposed API contract ──
    // Only the learning tree and lecture resources are delivered by the API.
    // Everything else below still reads fixtures, so those routes are
    // registered in debug only (see DeliveredFeatures).
    GoRoute(
        path: AppRoutes.firstLoginPassword,
        name: 'firstLoginPassword',
        builder: (context, state) => const FirstLoginPasswordScreen()),
    if (DeliveredFeatures.undeliveredVisible)
      GoRoute(
          path: AppRoutes.academyProfileSetup,
          name: 'academyProfileSetup',
          builder: (context, state) => const AcademyProfileSetupScreen()),
    GoRoute(
        path: AppRoutes.academyLearning,
        name: 'academyLearning',
        builder: (context, state) => const AcademyLearningScreen()),
    GoRoute(
        path: AppRoutes.candidateAssessment,
        name: 'candidateAssessment',
        builder: (context, state) {
          final id = state.pathParameters['assessment']!;
          final repository = context.read<AssessmentRepository>();
          return _protected(
            state,
            BlocProvider<AssessmentRunCubit>(
              create: (_) => AssessmentRunCubit(
                assessmentId: id,
                getAssessment: GetAssessment(repository),
                startAttempt: StartAssessmentAttempt(repository),
                getAttempt: GetAssessmentAttempt(repository),
                saveAnswer: SaveAssessmentAnswer(repository),
                submitAttempt: SubmitAssessmentAttempt(repository),
                now: DateTime.now,
              ),
              child: candidate.AssessmentScreen(
                assessmentId: id,
                // The server does not send `level_id` on the assessment yet,
                // so the level tree hands it over instead. The result screen
                // needs it to re-read the pin after a pass.
                levelId: state.uri.queryParameters['level'],
              ),
            ),
          );
        }),
    GoRoute(
        path: AppRoutes.candidateAssessmentResult,
        name: 'candidateAssessmentResult',
        builder: (context, state) {
          final repository = context.read<AssessmentRepository>();
          return _protected(
            state,
            MultiBlocProvider(
              providers: [
                BlocProvider<AssessmentResultCubit>(
                  create: (_) => AssessmentResultCubit(
                    getResult: GetAssessmentResult(repository),
                  ),
                ),
                // Owns the post-pass `GET /levels/{level}/progress` re-check.
                BlocProvider<LevelProgressCubit>(
                  create: (context) => LevelProgressCubit(
                    context.read<LearningCatalogRepository>(),
                  ),
                ),
              ],
              child: AssessmentResultScreen(
                assessmentId: state.pathParameters['assessment']!,
                attemptId: state.pathParameters['attempt']!,
                levelId: state.uri.queryParameters['level'],
              ),
            ),
          );
        }),
    GoRoute(
        path: AppRoutes.candidateAssessmentReview,
        name: 'candidateAssessmentReview',
        builder: (context, state) {
          final repository = context.read<AssessmentRepository>();
          return _protected(
            state,
            BlocProvider<AssessmentReviewCubit>(
              create: (_) => AssessmentReviewCubit(
                getReview: GetAssessmentReview(repository),
              ),
              child: AssessmentReviewScreen(
                assessmentId: state.pathParameters['assessment']!,
                attemptId: state.pathParameters['attempt']!,
              ),
            ),
          );
        }),
    GoRoute(
        path: AppRoutes.lectureAttachments,
        name: 'lectureAttachments',
        builder: (context, state) => LectureAttachmentsScreen(
              courseId: state.pathParameters['module']!,
              lectureId: state.pathParameters['lecture']!,
            )),
    GoRoute(
        path: AppRoutes.lectureAttachmentViewer,
        name: 'lectureAttachmentViewer',
        builder: (context, state) => AttachmentViewerScreen(
              courseId: state.pathParameters['module']!,
              lectureId: state.pathParameters['lecture']!,
              attachmentId: state.pathParameters['attachment']!,
              title: state.extra is String ? state.extra! as String : null,
            )),
    if (DeliveredFeatures.undeliveredVisible)
      GoRoute(
          path: AppRoutes.lectureComments,
          name: 'lectureComments',
          builder: (context, state) => CommentsScreen(
                scope: 'lectures',
                id: state.pathParameters['lecture']!,
              )),
    if (DeliveredFeatures.undeliveredVisible)
      GoRoute(
          path: AppRoutes.moduleDiscussions,
          name: 'moduleDiscussions',
          builder: (context, state) => ModuleDiscussionsScreen(
              moduleId: state.pathParameters['module']!)),
    if (DeliveredFeatures.undeliveredVisible)
      GoRoute(
          path: AppRoutes.moduleDiscussionDetail,
          name: 'moduleDiscussionDetail',
          builder: (context, state) => DiscussionDetailScreen(
                moduleId: state.pathParameters['module']!,
                threadId: state.pathParameters['thread']!,
              )),
    if (DeliveredFeatures.undeliveredVisible)
      GoRoute(
          path: AppRoutes.moduleExam,
          name: 'moduleExam',
          builder: (context, state) => AssessmentScreen(
                scope: AssessmentScope.module,
                id: state.pathParameters['module']!,
              )),
    if (DeliveredFeatures.undeliveredVisible)
      GoRoute(
          path: AppRoutes.levelExam,
          name: 'levelExam',
          builder: (context, state) => AssessmentScreen(
                scope: AssessmentScope.level,
                id: state.pathParameters['level']!,
              )),
    if (DeliveredFeatures.undeliveredVisible)
      GoRoute(
          path: AppRoutes.certificates,
          name: 'certificates',
          builder: (context, state) => const CertificatesScreen()),
    if (DeliveredFeatures.undeliveredVisible)
      GoRoute(
          path: AppRoutes.certificateViewer,
          name: 'certificateViewer',
          builder: (context, state) => CertificateViewerScreen(
                certificateId: state.pathParameters['id']!,
                title: state.extra is String ? state.extra! as String : null,
              )),
    if (DeliveredFeatures.undeliveredVisible)
      GoRoute(
          path: AppRoutes.notificationsInbox,
          name: 'notificationsInbox',
          builder: (context, state) => const NotificationsInboxScreen()),
    if (DeliveredFeatures.undeliveredVisible)
      GoRoute(
          path: AppRoutes.deviceChange,
          name: 'deviceChange',
          builder: (context, state) => const DeviceChangeScreen()),
    if (kDebugMode)
      GoRoute(
          path: AppRoutes.legacyCatalog,
          name: 'legacyCatalog',
          builder: (context, state) => const LegacyCatalogScreen()),
    if (kDebugMode)
      GoRoute(
          path: AppRoutes.dentalScenarios,
          name: 'dentalScenarios',
          builder: (context, state) => const DentalScenarioScreen()),
    if (kDebugMode)
      GoRoute(
        path: AppRoutes.uiShowcase,
        name: 'uiShowcase',
        builder: (context, state) => const UiShowcaseScreen(),
      ),
    if (kDebugMode && VideoProviderConfig.youtubeDemoEnabled)
      GoRoute(
        path: AppRoutes.youtubeDemo,
        name: 'youtubeDemo',
        builder: (context, state) => const YouTubeDemoScreen(),
      ),
  ],
);
