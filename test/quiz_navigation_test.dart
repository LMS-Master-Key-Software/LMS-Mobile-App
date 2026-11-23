import 'package:cources/src/app.dart';
import 'package:cources/src/features/courses/presentation/screens/course_detail_screen.dart';
import 'package:cources/src/features/learning/presentation/screens/checkout_screens.dart';
import 'package:cources/src/features/learning/presentation/screens/learning_screens.dart';
import 'package:cources/src/features/learning/presentation/screens/quiz_screens.dart';
import 'package:cources/src/features/learning/presentation/bloc/learning_bloc.dart';
import 'package:cources/src/shared/wrappers/state_wrapper.dart';
import 'package:cources/src/routing/app_router.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_test_helpers.dart';

void main() {
  testWidgets('enrolled learner can submit mock quiz, review and retry',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      child: const StateWrapper(child: App()),
    ));
    await settleLocalization(tester);
    appRouter.go(AppRoutes.legacyCatalog);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Courses').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Human Anatomy Essentials').first);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.byType(CourseDetailScreen),
      matching: find.text('Enroll for free'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(CheckoutScreen), findsOneWidget);
    await tester.tap(find.descendant(
      of: find.byType(CheckoutScreen),
      matching: find.text('Enroll for free'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(CurriculumScreen), findsOneWidget);
    final curriculum = find.byType(CurriculumScreen);
    expect(
      tester
          .element(curriculum)
          .read<LearningBloc>()
          .state
          .hasAccess('anatomy'),
      isTrue,
    );
    final takeQuiz = find.descendant(
      of: curriculum,
      matching: find.text('Take mock quiz'),
    );
    await tester.scrollUntilVisible(
      takeQuiz,
      250,
      scrollable: find
          .descendant(of: curriculum, matching: find.byType(Scrollable))
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(takeQuiz);
    await tester.pumpAndSettle();
    expect(find.byType(QuizInstructionsScreen), findsOneWidget);
    await tester.tap(find.text('Start quiz'));
    await tester.pumpAndSettle();
    expect(find.byType(QuizScreen), findsOneWidget);
    await tester.tap(find.text('Sagittal'));
    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skull'));
    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mediastinum'));
    await tester.ensureVisible(find.text('Submit'));
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit').last);
    await tester.pumpAndSettle();
    expect(find.byType(QuizResultScreen), findsOneWidget);
    expect(find.text('Passed'), findsOneWidget);
    await tester.tap(find.text('Review answers'));
    await tester.pumpAndSettle();
    expect(find.byType(QuizReviewScreen), findsOneWidget);
    expect(find.text('Your answer: Sagittal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
