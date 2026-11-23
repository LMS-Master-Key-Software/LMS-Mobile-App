import 'dart:convert';

import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/services/auth_token_store.dart';
import 'package:cources/src/services/session_expiry_service.dart';
import 'package:cources/src/shared/helpers/api_failure_handler.dart';
import 'package:cources/src/theme/theme.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader(this.translations);

  final Map<String, dynamic> translations;

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      translations;
}

class _RecordingTokenStore implements AuthTokenStorage {
  int clearCalls = 0;

  @override
  Future<void> clear() async => clearCalls++;

  @override
  Future<String?> read() async => 'token';

  @override
  Future<void> save(String token) async {}
}

Map<String, dynamic> _translations = const {};

/// Pumps a tiny app whose only job is to hand a real `BuildContext` to
/// [handleApiFailure] and record where it navigated.
Future<({GoRouter router, ApiFailurePresentation Function() run})> _pumpHost(
  WidgetTester tester,
  Failure failure, {
  AuthTokenStorage? tokenStore,
  SessionExpiryService? sessionExpiry,
}) async {
  late BuildContext hostContext;
  final router = GoRouter(
    initialLocation: '/host',
    routes: [
      GoRoute(
        path: '/host',
        builder: (context, state) {
          hostContext = context;
          return const Scaffold(body: Text('host'));
        },
      ),
      for (final path in [
        AppRoutes.accountSuspended,
        AppRoutes.deviceLimit,
        AppRoutes.changePassword,
        AppRoutes.authRequired,
      ])
        GoRoute(
          path: path,
          builder: (context, state) => Scaffold(body: Text('at $path')),
        ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    EasyLocalization(
      key: UniqueKey(),
      assetLoader: _TestAssetLoader(_translations),
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      saveLocale: false,
      child: Builder(
        builder: (context) => ScreenUtilInit(
          designSize: const Size(375, 812),
          child: MaterialApp.router(
            key: UniqueKey(),
            routerConfig: router,
            theme: buildLightTheme(primaryColorHex: '#3485FF'),
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  return (
    router: router,
    run: () => handleApiFailure(
          hostContext,
          failure,
          tokenStore: tokenStore,
          sessionExpiry: sessionExpiry,
        ),
  );
}

String _path(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.path;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final raw = await rootBundle.loadString('assets/translations/en.json');
    _translations = jsonDecode(raw) as Map<String, dynamic>;
  });

  testWidgets('ACCOUNT_SUSPENDED navigates and clears the token',
      (tester) async {
    final store = _RecordingTokenStore();
    final host = await _pumpHost(
      tester,
      const AccountSuspendedFailure('Suspended by an administrator.'),
      tokenStore: store,
    );

    final presentation = host.run();
    await tester.pumpAndSettle();

    expect(presentation, ApiFailurePresentation.navigated);
    expect(_path(host.router), AppRoutes.accountSuspended);
    expect(store.clearCalls, 1, reason: 'the local token must be dropped');
    expect(
      host.router.routerDelegate.currentConfiguration.uri
          .queryParameters['reason'],
      'Suspended by an administrator.',
    );
  });

  testWidgets('DEVICE_RESET_REQUIRED navigates to the device limit screen',
      (tester) async {
    final host = await _pumpHost(
      tester,
      const DeviceResetRequiredFailure('Active on another device.'),
    );

    final presentation = host.run();
    await tester.pumpAndSettle();

    expect(presentation, ApiFailurePresentation.navigated);
    expect(_path(host.router), AppRoutes.deviceLimit);
  });

  testWidgets('PASSWORD_CHANGE_REQUIRED forces S009', (tester) async {
    final host = await _pumpHost(
      tester,
      const PasswordChangeRequiredFailure('Replace the initial password.'),
    );

    final presentation = host.run();
    await tester.pumpAndSettle();

    expect(presentation, ApiFailurePresentation.navigated);
    expect(_path(host.router), AppRoutes.changePassword);
  });

  testWidgets('UNAUTHENTICATED expires the session and goes to S039',
      (tester) async {
    final expiry = SessionExpiryService.instance;
    var expiredCount = 0;
    final subscription = expiry.expired.listen((_) => expiredCount++);
    addTearDown(subscription.cancel);

    final host = await _pumpHost(
      tester,
      const UnauthorizedFailure('Session ended.'),
      sessionExpiry: expiry,
    );

    final presentation = host.run();
    await tester.pumpAndSettle();

    expect(presentation, ApiFailurePresentation.navigated);
    expect(_path(host.router), AppRoutes.authRequired);
    expect(expiredCount, 1);
  });

  testWidgets('LEVEL_NOT_AVAILABLE stays put and reports a toast',
      (tester) async {
    final host = await _pumpHost(
      tester,
      const LevelNotAvailableFailure('This Level has no published release.'),
    );

    final presentation = host.run();
    await tester.pumpAndSettle();

    expect(presentation, ApiFailurePresentation.toast);
    expect(_path(host.router), '/host', reason: 'transient, so no navigation');
  });

  testWidgets('full-screen failures are left to the caller', (tester) async {
    for (final failure in const <Failure>[
      LevelAccessDeniedFailure('Level access is denied.'),
      ContentNotAvailableFailure('Content is unavailable.'),
      AssessmentNotAvailableFailure('Assessment is not available.'),
    ]) {
      final host = await _pumpHost(tester, failure);
      final presentation = host.run();
      await tester.pumpAndSettle();

      expect(presentation, ApiFailurePresentation.inline, reason: '$failure');
      expect(_path(host.router), '/host');
      expect(isFullScreenFailure(failure), isTrue);
    }
  });

  testWidgets('ordinary failures stay inline', (tester) async {
    final host = await _pumpHost(
      tester,
      const NetworkFailure('Offline.'),
    );

    expect(host.run(), ApiFailurePresentation.inline);
    expect(isFullScreenFailure(const NetworkFailure('Offline.')), isFalse);
  });

  group('apiFailureCopy', () {
    test('prefers the backend message over local fallback copy', () {
      final copy = apiFailureCopy(
        const LevelAccessDeniedFailure('You are not enrolled in Level 3.'),
      );
      expect(copy.message, 'You are not enrolled in Level 3.');
    });

    test('falls back to localized copy when the server says nothing', () {
      final copy = apiFailureCopy(const ContentNotAvailableFailure(''));
      expect(copy.message, isNotEmpty);
      expect(copy.title, isNotEmpty);
    });
  });
}
