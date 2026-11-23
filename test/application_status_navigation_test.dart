import 'package:cources/src/app.dart';
import 'package:cources/src/features/app_status/presentation/screens/app_status_screens.dart';
import 'package:cources/src/features/profile/presentation/screens/account_extension_screens.dart';
import 'package:cources/src/routing/app_router.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/shared/wrappers/state_wrapper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_test_helpers.dart';

void main() {
  testWidgets('unknown, status, update and about routes recover',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
        appName: 'Master key academy',
        packageName: 'com.example.cources',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: 'test');
    await EasyLocalization.ensureInitialized();
    appRouter.go(AppRoutes.onboarding);
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      child: const StateWrapper(child: App()),
    ));
    await settleLocalization(tester);

    appRouter.go('/missing-candidate-page');
    await tester.pumpAndSettle();
    expect(find.byType(UnknownRouteScreen), findsOneWidget);
    await tester.tap(find.text('Go to home'));
    await tester.pumpAndSettle();
    expect(find.byType(UnknownRouteScreen), findsNothing);

    appRouter
        .goNamed('applicationStatus', pathParameters: {'issue': 'offline'});
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationStatusScreen), findsOneWidget);
    expect(find.text("You're offline"), findsWidgets);

    appRouter.go(AppRoutes.updateRequired);
    await tester.pumpAndSettle();
    expect(find.byType(UpdateRequiredScreen), findsOneWidget);

    appRouter.go(AppRoutes.about);
    await tester.pumpAndSettle();
    expect(find.byType(AboutAcademyScreen), findsOneWidget);
    expect(find.text('Master key academy'), findsOneWidget);
  });
}
