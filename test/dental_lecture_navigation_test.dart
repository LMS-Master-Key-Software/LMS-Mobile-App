import 'package:cources/src/app.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/dental/presentation/screens/lecture_screens.dart';
import 'package:cources/src/features/dental/presentation/screens/level_screens.dart';
import 'package:cources/src/features/dental/presentation/screens/dental_community_screen.dart';
import 'package:cources/src/features/home/presentation/screens/notifications_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/dental_quiz_screen.dart';
import 'package:cources/src/routing/app_router.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/shared/wrappers/state_wrapper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_test_helpers.dart';

void main() {
  initializeMockApiRuntime();

  testWidgets('approved Level 1 candidate opens lecture, player and Ask',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final auth = FakeAuthRepository()..restoredUser = verifiedUser;
    addTearDown(auth.dispose);
    appRouter.go(AppRoutes.onboarding);
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      child: StateWrapper(authRepository: auth, child: const App()),
    ));
    await tester.pumpAndSettle();
    final candidate = tester.element(find.byType(App)).read<CandidateCubit>();
    candidate.setDemoScenario(VerificationStatus.approved, level: 1);
    candidate.activateDemoCourse('foundations');
    appRouter.goNamed('dentalModule', pathParameters: {'id': 'foundations'});
    await tester.pumpAndSettle();
    expect(find.byType(DentalModuleScreen), findsOneWidget);
    await tester.tap(find.text('Oral anatomy and landmarks'));
    await tester.pumpAndSettle();
    expect(find.byType(DentalLectureScreen), findsOneWidget);
    await tester.tap(find.text('Open video player'));
    await tester.pumpAndSettle();
    expect(find.byType(DentalPlayerScreen), findsOneWidget);
    expect(find.text('Simulated playback controls'), findsOneWidget);
    await tester.tap(find.text('Fullscreen'));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(find.text('Exit fullscreen'),
        find.byType(Scrollable).last, const Offset(0, -250));
    await tester.ensureVisible(find.text('Exit fullscreen'));
    await tester.pumpAndSettle();
    expect(find.text('Exit fullscreen'), findsOneWidget);
    await tester.tap(find.text('Exit fullscreen'));
    await tester.pumpAndSettle();
    expect(find.text('Fullscreen'), findsOneWidget);
    appRouter.goNamed('dentalAsk',
        pathParameters: {'module': 'foundations', 'lecture': 'anatomy'});
    await tester.pumpAndSettle();
    expect(find.byType(DentalAskScreen), findsOneWidget);
    expect(find.text('Which landmark helps locate the mental foramen?'),
        findsOneWidget);
    await tester
        .tap(find.text('Which landmark helps locate the mental foramen?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report content'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spam'));
    await tester.pumpAndSettle();
    expect(
        candidate.state.reportedPosts['ask:anatomy:sample_anatomy_1'], 'spam');
    appRouter.goNamed('notifications');
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    await tester.dragUntilVisible(find.text('Dental Foundations'),
        find.byType(Scrollable).last, const Offset(0, -220));
    await tester.tap(find.text('Dental Foundations'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationDetailScreen), findsOneWidget);
    expect(candidate.state.readNotifications, contains('course_foundations'));
    appRouter.goNamed('notifications');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approved').first);
    await tester.pumpAndSettle();
    expect(find.byType(NotificationDetailScreen), findsOneWidget);
    expect(candidate.state.readNotifications, contains('verification'));
    appRouter.goNamed('dentalQuiz',
        pathParameters: {'module': 'foundations', 'lecture': 'anatomy'});
    await tester.pumpAndSettle();
    expect(find.byType(DentalQuizScreen), findsOneWidget);
    await tester.tap(find.text('Start quiz'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quiz-question-1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('quiz-question-2')));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quiz-question-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lingual'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cementum'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit').last);
    await tester.pumpAndSettle();
    expect(find.byType(DentalQuizResultScreen), findsOneWidget);
    expect(candidate.state.quizAttempts['anatomy']!.last, 2);
  });
}
