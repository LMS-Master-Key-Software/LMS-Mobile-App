import 'package:cources/src/app.dart';
import 'package:cources/src/features/learning/presentation/screens/checkout_screens.dart';
import 'package:cources/src/features/learning/presentation/screens/learning_screens.dart';
import 'package:cources/src/shared/wrappers/state_wrapper.dart';
import 'package:cources/src/routing/app_router.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_test_helpers.dart';

void main() {
  testWidgets('guest can discover and enroll in a free medical course',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    appRouter.go(AppRoutes.onboarding);
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      child: const StateWrapper(child: App()),
    ));
    await settleLocalization(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    appRouter.go(AppRoutes.legacyCatalog);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Courses').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Human Anatomy Essentials').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enroll for free'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckoutScreen), findsOneWidget);
    await tester.tap(find.text('Enroll for free').last);
    await tester.pumpAndSettle();
    expect(find.byType(CurriculumScreen), findsOneWidget);
    expect(find.text('Anatomical position and planes'), findsOneWidget);
    await tester.tap(find.text('Anatomical position and planes'));
    await tester.pumpAndSettle();
    expect(find.byType(LearningLessonScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mark as completed'), 250);
    await tester.tap(find.text('Mark as completed'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Next'), 250);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('The skeletal system'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
