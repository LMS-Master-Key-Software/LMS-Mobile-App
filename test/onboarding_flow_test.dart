import 'package:cources/src/features/onboarding/data/onboarding_preferences.dart';
import 'package:cources/src/features/onboarding/presentation/screens/onboarding_page.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _replayDonePath = '/test/replay-done';

GoRouter _router() {
  return GoRouter(
    initialLocation: AppRoutes.onboarding,
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => OnboardingPage(
          replay: state.uri.queryParameters['replay'] == '1',
          returnTo: state.uri.queryParameters['from'],
        ),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) =>
            const Scaffold(body: Text('signup-destination')),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) =>
            const Scaffold(body: Text('login-destination')),
      ),
      GoRoute(
        path: _replayDonePath,
        builder: (context, state) => const Scaffold(body: Text('replay-done')),
      ),
    ],
  );
}

class _TestApp extends StatelessWidget {
  const _TestApp({
    required this.router,
    required this.textScale,
  });

  final GoRouter router;
  final ValueNotifier<double> textScale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      builder: (context, child) => ValueListenableBuilder<double>(
        valueListenable: textScale,
        builder: (context, scale, _) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
          ),
          child: child!,
        ),
      ),
    );
  }
}

Future<void> _pumpTestApp(
    WidgetTester tester, GoRouter router, ValueNotifier<double> textScale,
    {Locale locale = const Locale('en')}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(textScale.dispose);
  await EasyLocalization.ensureInitialized();
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: locale,
      saveLocale: false,
      child: _TestApp(router: router, textScale: textScale),
    ),
  );
  await tester.pumpAndSettle();
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await tester.pumpAndSettle();
}

Future<void> _tapNext(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('onboarding-next')));
  await tester.pumpAndSettle();
}

Future<void> _goToOnboarding(WidgetTester tester, GoRouter router) async {
  router.go(_replayDonePath);
  await tester.pumpAndSettle();
  router.go(AppRoutes.onboarding);
  await tester.pumpAndSettle();
}

void main() {
  test('onboarding preferences persist completion and reset', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = OnboardingPreferences();

    expect(await preferences.isComplete(), isFalse);
    await preferences.complete();
    expect(await preferences.isComplete(), isTrue);
    await preferences.reset();
    expect(await preferences.isComplete(), isFalse);
  });

  testWidgets('onboarding flows, responsive layout and RTL actions work',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final router = _router();
    final textScale = ValueNotifier<double>(1);
    await _pumpTestApp(tester, router, textScale);

    expect(find.text('Your Fellowship Journey Starts Here'), findsOneWidget);
    expect(find.byKey(const Key('onboarding-skip')), findsOneWidget);

    await _tapNext(tester);
    expect(find.text('Expert Lectures. Protected Learning.'), findsOneWidget);

    await _tapNext(tester);
    expect(find.text('Practice. Progress. Succeed.'), findsOneWidget);
    expect(find.byKey(const Key('onboarding-get-started')), findsOneWidget);
    expect(find.byKey(const Key('onboarding-sign-in')), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding-get-started')));
    await tester.pumpAndSettle();
    expect(find.text('signup-destination'), findsOneWidget);
    expect(await OnboardingPreferences().isComplete(), isTrue);
    expect(tester.takeException(), isNull);

    await _goToOnboarding(tester, router);
    await tester.tap(find.byKey(const Key('onboarding-skip')));
    await tester.pumpAndSettle();
    expect(find.text('login-destination'), findsOneWidget);
    expect(tester.takeException(), isNull);

    router.go('${AppRoutes.onboarding}?replay=1&from=$_replayDonePath');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onboarding-skip')), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    await tester.tap(find.byKey(const Key('onboarding-skip')));
    await tester.pumpAndSettle();
    expect(find.text('replay-done'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(320, 568);
    textScale.value = 1.35;
    await _goToOnboarding(tester, router);
    expect(tester.takeException(), isNull);
    await _tapNext(tester);
    expect(tester.takeException(), isNull);
    await _tapNext(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('onboarding-get-started')), findsOneWidget);
  });

  testWidgets('onboarding Arabic RTL actions work', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final router = _router();
    final textScale = ValueNotifier<double>(1);
    await _pumpTestApp(tester, router, textScale, locale: const Locale('ar'));
    expect(find.text('رحلتك نحو الزمالة تبدأ هنا'), findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);
    await _tapNext(tester);
    await _tapNext(tester);
    expect(find.byKey(const Key('onboarding-get-started')), findsOneWidget);
    expect(find.byKey(const Key('onboarding-sign-in')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
