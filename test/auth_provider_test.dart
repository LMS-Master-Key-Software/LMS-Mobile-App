import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/auth/presentation/screens/login_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/signup_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:cources/src/features/auth/presentation/screens/change_password_screen.dart';
import 'package:cources/src/shared/wrappers/state_wrapper.dart';
import 'package:cources/src/theme/theme.dart';

Widget _buildTestApp(Widget child) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => child,
      ),
    ],
  );
  return StateWrapper(
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      child: MaterialApp.router(
        theme: buildLightTheme(primaryColorHex: '#3485FF'),
        routerConfig: router,
      ),
    ),
  );
}

void main() {
  testWidgets('StateWrapper provides AuthBloc and SessionBloc',
      (WidgetTester tester) async {
    late BuildContext capturedContext;

    await tester.pumpWidget(
      _buildTestApp(
        Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(() => capturedContext.read<AuthBloc>(), returnsNormally);
    expect(() => capturedContext.read<SessionBloc>(), returnsNormally);
  });

  testWidgets('LoginScreen builds without ProviderNotFoundException',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildTestApp(const LoginScreen()));
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('SignupScreen builds without ProviderNotFoundException',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildTestApp(const SignupScreen()));
    expect(find.byType(SignupScreen), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen builds without ProviderNotFoundException',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildTestApp(const ForgotPasswordScreen()));
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
  });

  for (final (name, screen) in <(String, Widget)>[
    ('VerifyEmailScreen', const VerifyEmailScreen(email: 'new@example.com')),
    (
      'ResetPasswordScreen',
      const ResetPasswordScreen(
        email: 'new@example.com',
        token: 'token',
      )
    ),
    ('ChangePasswordScreen', const ChangePasswordScreen()),
  ]) {
    testWidgets('$name builds without ProviderNotFoundException',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildTestApp(screen));
      expect(tester.takeException(), isNull);
    });
  }
}
