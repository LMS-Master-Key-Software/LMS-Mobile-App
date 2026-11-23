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
  testWidgets('paid course demo failure can retry to success', (tester) async {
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
    await tester.pumpAndSettle();
    await tester.tap(find.text('Courses').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clinical Cardiology Basics').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enroll · demo payment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue to demo payment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simulate failure'));
    await tester.tap(find.text('Run demo payment'));
    await tester.pumpAndSettle();
    expect(find.text('Demo payment failed'), findsOneWidget);
    await tester.tap(find.text('Retry payment'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckoutScreen), findsOneWidget);
    await tester.tap(find.text('Continue to demo payment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Run demo payment'));
    await tester.pumpAndSettle();
    expect(find.text('Demo payment successful'), findsOneWidget);
    await tester.tap(find.text('Open learning'));
    await tester.pumpAndSettle();
    expect(find.byType(CurriculumScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
