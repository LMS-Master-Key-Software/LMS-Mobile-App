import 'dart:convert';

import 'package:cources/src/features/app_status/presentation/screens/account_blocked_screens.dart';
import 'package:cources/src/features/auth/presentation/providers/initial_password_cubit.dart';
import 'package:cources/src/features/auth/presentation/providers/login_cubit.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/auth/presentation/screens/change_password_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/login_screen.dart';
import 'package:cources/src/features/profile/presentation/screens/profile_screens.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/theme/theme.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader(this.translations);

  final Map<String, dynamic> translations;

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      translations;
}

Map<String, dynamic> _translations = const {};

GoRouter _router({
  required String initialLocation,
  ValueChanged<Uri>? onLogin,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) {
          onLogin?.call(state.uri);
          return onLogin == null
              ? const LoginScreen()
              : const Scaffold(body: Text('login target'));
        },
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const Scaffold(body: Text('home')),
      ),
      GoRoute(
        path: AppRoutes.candidateWelcome,
        builder: (context, state) =>
            const Scaffold(body: Text('candidate welcome')),
      ),
      GoRoute(
        path: AppRoutes.authRequired,
        builder: (context, state) => const AuthRequiredScreen(),
      ),
      GoRoute(
        path: AppRoutes.accountSuspended,
        builder: (context, state) => AccountSuspendedScreen(
          reason: state.uri.queryParameters['reason'],
        ),
      ),
      GoRoute(
        path: AppRoutes.deviceLimit,
        builder: (context, state) => DeviceLimitScreen(
          reason: state.uri.queryParameters['reason'],
        ),
      ),
      GoRoute(
        path: AppRoutes.contactSupport,
        builder: (context, state) => const Scaffold(body: Text('support')),
      ),
    ],
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required GoRouter router,
  required FakeAuthRepository repository,
}) async {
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
        builder: (context) => MultiBlocProvider(
          key: UniqueKey(),
          providers: [
            BlocProvider<LoginCubit>(
              create: (_) => LoginCubit(repository),
            ),
            BlocProvider<InitialPasswordCubit>(
              create: (_) => InitialPasswordCubit(repository),
            ),
            // AuthRequiredScreen records the guest choice on the session.
            BlocProvider<SessionBloc>(
              create: (_) => SessionBloc(repository: repository),
            ),
          ],
          child: ScreenUtilInit(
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
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _enterLogin(
  WidgetTester tester, {
  String email = 'candidate@example.com',
  String password = 'Password1',
}) async {
  await tester.enterText(find.byKey(const Key('login-email')), email);
  await tester.enterText(find.byKey(const Key('login-password')), password);
  await tester.tap(find.byKey(const Key('login-submit')));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final raw = await rootBundle.loadString('assets/translations/en.json');
    _translations = jsonDecode(raw) as Map<String, dynamic>;
  });

  testWidgets('login shows 422 field errors under the matching fields',
      (tester) async {
    final repository = FakeAuthRepository()
      ..failure = const ValidationFailure(
        'Check the form.',
        fieldErrors: {
          'email': ['Enter a valid email address.'],
          'password': ['The password field is required.'],
        },
      );
    addTearDown(repository.dispose);
    final router = _router(initialLocation: AppRoutes.login);
    addTearDown(router.dispose);

    await _pump(tester, router: router, repository: repository);
    await _enterLogin(tester);

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('The password field is required.'), findsOneWidget);
    expect(repository.loginCalls, 1);
  });

  testWidgets('login navigates to the dashboard on success', (tester) async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    final router = _router(initialLocation: AppRoutes.login);
    addTearDown(router.dispose);

    await _pump(tester, router: router, repository: repository);
    await _enterLogin(tester);

    expect(find.text('home'), findsOneWidget);
    expect(repository.loginCalls, 1);
  });

  group('the login flowchart routes each account state', () {
    testWidgets('a pending account is forced to the initial password screen',
        (tester) async {
      final repository = FakeAuthRepository()..requiresPasswordChange = true;
      addTearDown(repository.dispose);
      final router = _router(initialLocation: AppRoutes.login);
      addTearDown(router.dispose);

      await _pump(tester, router: router, repository: repository);
      await _enterLogin(tester, password: 'Temp1234');

      // S009, not Home.
      expect(find.byKey(const Key('initial-password-submit')), findsOneWidget);
      expect(find.text('home'), findsNothing);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.changePassword,
      );
    });

    testWidgets('the initial password screen offers no way back',
        (tester) async {
      final repository = FakeAuthRepository()..requiresPasswordChange = true;
      addTearDown(repository.dispose);
      final router = _router(initialLocation: AppRoutes.login);
      addTearDown(router.dispose);

      await _pump(tester, router: router, repository: repository);
      await _enterLogin(tester, password: 'Temp1234');

      expect(find.byType(BackButton), findsNothing);
      // A PopScope above the form refuses the system back gesture.
      final blocking = find.ancestor(
        of: find.byKey(const Key('initial-password-submit')),
        matching: find.byWidgetPredicate(
          (widget) => widget is PopScope && widget.canPop == false,
        ),
      );
      expect(blocking, findsWidgets);
    });

    testWidgets('an active account continues to home', (tester) async {
      final repository = FakeAuthRepository()..requiresPasswordChange = false;
      addTearDown(repository.dispose);
      final router = _router(initialLocation: AppRoutes.login);
      addTearDown(router.dispose);

      await _pump(tester, router: router, repository: repository);
      await _enterLogin(tester);

      expect(find.text('home'), findsOneWidget);
      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.home,
      );
    });

    testWidgets('a suspended account lands on the suspended screen',
        (tester) async {
      final repository = FakeAuthRepository()
        ..failure = const AccountSuspendedFailure(
          'Your account was suspended on 12 November.',
        );
      addTearDown(repository.dispose);
      final router = _router(initialLocation: AppRoutes.login);
      addTearDown(router.dispose);

      await _pump(tester, router: router, repository: repository);
      await _enterLogin(tester);

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.accountSuspended,
      );
      // The backend's own reason reaches the candidate verbatim.
      expect(
        find.text('Your account was suspended on 12 November.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('account-suspended-support')),
        findsOneWidget,
      );
    });

    testWidgets('a device conflict lands on the device limit screen',
        (tester) async {
      final repository = FakeAuthRepository()
        ..failure = const DeviceResetRequiredFailure(
          'This account is active on another device.',
        );
      addTearDown(repository.dispose);
      final router = _router(initialLocation: AppRoutes.login);
      addTearDown(router.dispose);

      await _pump(tester, router: router, repository: repository);
      await _enterLogin(tester);

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.deviceLimit,
      );
      expect(
        find.text('This account is active on another device.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('device-limit-support')), findsOneWidget);
    });

    testWidgets('a forced password change redirects to S009', (tester) async {
      final repository = FakeAuthRepository()
        ..failure = const PasswordChangeRequiredFailure(
          'Change the initial password to continue.',
        );
      addTearDown(repository.dispose);
      final router = _router(initialLocation: AppRoutes.login);
      addTearDown(router.dispose);

      await _pump(tester, router: router, repository: repository);
      await _enterLogin(tester);

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutes.changePassword,
      );
    });
  });

  testWidgets('login shows a generic error banner for network failures',
      (tester) async {
    final repository = FakeAuthRepository()
      ..failure = const NetworkFailure('offline');
    addTearDown(repository.dispose);
    final router = _router(initialLocation: AppRoutes.login);
    addTearDown(router.dispose);

    await _pump(tester, router: router, repository: repository);
    await _enterLogin(tester);

    expect(find.textContaining('No internet connection'), findsOneWidget);
  });

  testWidgets('initial password rejects a mismatch before the API',
      (tester) async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    final router = _router(initialLocation: AppRoutes.changePassword);
    addTearDown(router.dispose);

    await _pump(tester, router: router, repository: repository);
    await tester.enterText(
        find.byKey(const Key('initial-password-current')), 'Password1');
    await tester.enterText(
        find.byKey(const Key('initial-password-new')), 'Password2');
    await tester.enterText(
        find.byKey(const Key('initial-password-confirm')), 'Password3');
    await tester.tap(find.byKey(const Key('initial-password-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(repository.changePasswordCalls, 0);
  });

  testWidgets('initial password maps server errors and navigates on success',
      (tester) async {
    final repository = FakeAuthRepository()
      ..failure = const ValidationFailure(
        'Check the form.',
        fieldErrors: {
          'current_password': ['The current password is incorrect.'],
        },
      );
    addTearDown(repository.dispose);
    final router = _router(initialLocation: AppRoutes.changePassword);
    addTearDown(router.dispose);

    await _pump(tester, router: router, repository: repository);
    await tester.enterText(
        find.byKey(const Key('initial-password-current')), 'Password1');
    await tester.enterText(
        find.byKey(const Key('initial-password-new')), 'Password2');
    await tester.enterText(
        find.byKey(const Key('initial-password-confirm')), 'Password2');
    await tester.tap(find.byKey(const Key('initial-password-submit')));
    await tester.pumpAndSettle();

    expect(find.text('The current password is incorrect.'), findsOneWidget);

    repository.failure = null;
    await tester.tap(find.byKey(const Key('initial-password-submit')));
    await tester.pumpAndSettle();

    expect(find.text('home'), findsOneWidget);
    expect(repository.changePasswordCalls, 2);
  });

  testWidgets('auth required sign-in keeps the return path', (tester) async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    Uri? loginUri;
    final router = _router(
      initialLocation:
          '${AppRoutes.authRequired}?from=%2Fprofile%2Fsettings&expired=1',
      onLogin: (uri) => loginUri = uri,
    );
    addTearDown(router.dispose);

    await _pump(tester, router: router, repository: repository);
    await tester.tap(find.byKey(const Key('auth-required-sign-in')));
    await tester.pumpAndSettle();

    expect(find.text('login target'), findsOneWidget);
    expect(loginUri?.path, '/login');
  });

  testWidgets('auth required continue-as-guest enters guest browsing',
      (tester) async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    final router = _router(initialLocation: AppRoutes.authRequired);
    addTearDown(router.dispose);

    await _pump(tester, router: router, repository: repository);
    await tester.tap(find.byKey(const Key('auth-required-guest')));
    await tester.pumpAndSettle();

    // Nothing to pop back to, so the guest lands in the app shell rather than
    // on the pre-sign-in welcome gate.
    expect(find.text('home'), findsOneWidget);
  });
}
