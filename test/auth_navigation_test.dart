import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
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

void main() {
  testWidgets('auth arrows stay in the sign-in journey', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
    final repository = FakeAuthRepository();
    final router = GoRouter(
      initialLocation: AppRoutes.signup,
      routes: [
        GoRoute(
          path: AppRoutes.signup,
          builder: (context, state) => const SignupScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: AppRoutes.candidateWelcome,
          builder: (context, state) =>
              const Scaffold(body: Text('auth-welcome')),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const Scaffold(body: Text('guest-home')),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(repository.dispose);

    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      child: Builder(
        builder: (context) => BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(repository: repository),
          child: ScreenUtilInit(
            designSize: const Size(375, 812),
            child: MaterialApp.router(
              routerConfig: router,
              theme: buildLightTheme(primaryColorHex: '#3485FF'),
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(SignupScreen), findsOneWidget);
    expect(find.text('MK'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Continue as guest'), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
    expect(find.text('auth-welcome'), findsOneWidget);
    expect(find.text('guest-home'), findsNothing);
  });
}
