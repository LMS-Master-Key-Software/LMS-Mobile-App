import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/auth/presentation/screens/login_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/signup_screen.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/theme/theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

class _AuthTestApp extends StatelessWidget {
  const _AuthTestApp({
    required this.router,
    required this.authRepository,
    required this.textScale,
    required this.viewInsets,
  });

  final GoRouter router;
  final FakeAuthRepository authRepository;
  final double textScale;
  final EdgeInsets viewInsets;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(repository: authRepository),
        ),
        BlocProvider<SessionBloc>(
          create: (_) => SessionBloc(repository: authRepository),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        child: MaterialApp.router(
          routerConfig: router,
          theme: buildLightTheme(primaryColorHex: '#3485FF'),
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(textScale),
              viewInsets: viewInsets,
            ),
            child: child!,
          ),
        ),
      ),
    );
  }
}

GoRouter _router({required String initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const Scaffold(body: Text('forgot')),
      ),
      GoRoute(
        path: AppRoutes.terms,
        builder: (context, state) => const Scaffold(body: Text('terms')),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        builder: (context, state) => const Scaffold(body: Text('privacy')),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const Scaffold(body: Text('home')),
      ),
    ],
  );
}

Future<GoRouter> _pump(
  WidgetTester tester, {
  required String initialLocation,
  required FakeAuthRepository repository,
  double textScale = 1,
  EdgeInsets viewInsets = EdgeInsets.zero,
  Locale locale = const Locale('en'),
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await EasyLocalization.ensureInitialized();
  final router = _router(initialLocation: initialLocation);
  addTearDown(router.dispose);
  addTearDown(repository.dispose);

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: locale,
      saveLocale: false,
      child: _AuthTestApp(
        router: router,
        authRepository: repository,
        textScale: textScale,
        viewInsets: viewInsets,
      ),
    ),
  );
  await tester.pumpAndSettle();
  for (var attempt = 0; attempt < 20; attempt++) {
    if (find.byType(LoginScreen).evaluate().isNotEmpty ||
        find.byType(SignupScreen).evaluate().isNotEmpty) {
      break;
    }
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pumpAndSettle();
  }
  return router;
}

void main() {
  testWidgets('auth screens stay usable on compact layouts', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final router = await _pump(
      tester,
      initialLocation: AppRoutes.signup,
      repository: FakeAuthRepository(),
      textScale: 1.6,
      viewInsets: const EdgeInsets.only(bottom: 280),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SignupScreen), findsOneWidget);

    await tester.dragUntilVisible(
      find.byKey(const Key('signup-submit')),
      find.byType(SingleChildScrollView),
      const Offset(0, -220),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('signup-submit')), findsOneWidget);
    expect(tester.takeException(), isNull);

    router.go('${AppRoutes.login}?session=expired&from=%2Fprofile%2Fsettings');
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(
      find.text('Your session has expired. Sign in again to continue.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('login-submit')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('signup stays readable in Arabic on a compact layout',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pump(
      tester,
      initialLocation: AppRoutes.signup,
      repository: FakeAuthRepository(),
      textScale: 1.6,
      viewInsets: const EdgeInsets.only(bottom: 280),
      locale: const Locale('ar'),
    );

    expect(find.text('إنشاء حساب'), findsWidgets);
    expect(find.byKey(const Key('signup-submit')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
