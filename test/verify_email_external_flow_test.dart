import 'dart:async';

import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/theme/theme.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

const _verifiedCandidate = AppUser(
  id: 'user-2',
  email: 'new@example.com',
  name: 'New Candidate',
  emailVerified: true,
);

class _ExternalVerificationRepository extends FakeAuthRepository {
  _ExternalVerificationRepository() : super(user: unverifiedUser) {
    restoredUser = unverifiedUser;
  }

  bool externallyVerified = false;
  String? lastToken;
  Completer<Either<Failure, AppUser>>? pendingVerification;

  @override
  FutureEither<AppUser?> checkAuthState() => Future.value(
      right(externallyVerified ? _verifiedCandidate : unverifiedUser));

  @override
  FutureEither<AppUser> verifyEmail({
    required String email,
    String? code,
    String? token,
  }) {
    verifyCalls++;
    lastToken = token;
    if (pendingVerification case final pending?) return pending.future;
    return Future.value(externallyVerified
        ? right(_verifiedCandidate)
        : left(const ValidationFailure('Email is not verified yet.')));
  }
}

Future<GoRouter> _pumpFlow(
  WidgetTester tester,
  _ExternalVerificationRepository repository, {
  String? staleToken,
}) async {
  final candidate = CandidateCubit()
    ..setDemoScenario(VerificationStatus.profileIncomplete);
  final router = GoRouter(
    initialLocation: AppRoutes.verifyEmail,
    routes: [
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (_, __) => VerifyEmailScreen(
          email: unverifiedUser.email,
          token: staleToken,
        ),
      ),
      GoRoute(
        path: AppRoutes.candidateProfile,
        builder: (_, __) => const Scaffold(body: Text('Profile completion')),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (_, __) => const Scaffold(body: Text('Account status check')),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const Scaffold(body: Text('Sign in')),
      ),
    ],
  );
  await tester.pumpWidget(EasyLocalization(
    supportedLocales: const [Locale('en'), Locale('ar')],
    path: 'assets/translations',
    fallbackLocale: const Locale('en'),
    saveLocale: false,
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc(repository: repository)),
        BlocProvider(create: (_) => SessionBloc(repository: repository)),
        BlocProvider<CandidateCubit>.value(value: candidate),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        child: MaterialApp.router(
          theme: buildLightTheme(primaryColorHex: '#3485FF'),
          routerConfig: router,
        ),
      ),
    ),
  ));
  await settleLocalization(tester);
  return router;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('browser verification continues to profile completion',
      (tester) async {
    final repository = _ExternalVerificationRepository();
    final router = await _pumpFlow(tester, repository);
    repository.externallyVerified = true;

    await tester.tap(find.text('auth.verify_email_button'));
    await tester.pumpAndSettle();

    expect(repository.verifyCalls, 1);
    expect(repository.lastToken, isNull);
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    await repository.dispose();
    router.dispose();
  });

  testWidgets('consumed browser action code is never reused', (tester) async {
    final repository = _ExternalVerificationRepository()
      ..externallyVerified = true;
    final router = await _pumpFlow(tester, repository, staleToken: 'consumed');

    expect(repository.verifyCalls, 1);
    expect(repository.lastToken, isNull);
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    await repository.dispose();
    router.dispose();
  });

  testWidgets('returning from browser refreshes on app resume', (tester) async {
    final repository = _ExternalVerificationRepository();
    final router = await _pumpFlow(tester, repository);
    expect(repository.verifyCalls, 0);
    repository.externallyVerified = true;

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(repository.verifyCalls, 1);
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    await repository.dispose();
    router.dispose();
  });

  testWidgets('unverified user stays on screen and can resend once',
      (tester) async {
    final repository = _ExternalVerificationRepository();
    final router = await _pumpFlow(tester, repository);

    await tester.tap(find.text('auth.verify_email_button'));
    await tester.pumpAndSettle();
    expect(
        router.routeInformationProvider.value.uri.path, AppRoutes.verifyEmail);
    expect(repository.verifyCalls, 1);
    expect(find.text('auth.resend_verification'), findsOneWidget);

    await tester.tap(find.text('auth.resend_verification'));
    await tester.pump();
    await tester.pump();
    expect(repository.resendCalls, 1);
    expect(find.textContaining('auth.resend_in'), findsOneWidget);
    await tester.tap(find.textContaining('auth.resend_in'));
    await tester.pump();
    expect(repository.resendCalls, 1);
    await repository.dispose();
    router.dispose();
  });

  testWidgets('manual verification retry clears stale error and continues',
      (tester) async {
    final repository = _ExternalVerificationRepository();
    final router = await _pumpFlow(tester, repository);

    await tester.tap(find.text('auth.verify_email_button'));
    await tester.pumpAndSettle();
    expect(
        router.routeInformationProvider.value.uri.path, AppRoutes.verifyEmail);

    repository.externallyVerified = true;
    await tester.tap(find.text('auth.verify_email_button'));
    await tester.pumpAndSettle();

    expect(repository.verifyCalls, 2);
    expect(router.routeInformationProvider.value.uri.path, AppRoutes.home);
    await repository.dispose();
    router.dispose();
  });

  testWidgets('repeat taps do not start concurrent verification requests',
      (tester) async {
    final repository = _ExternalVerificationRepository()
      ..pendingVerification = Completer<Either<Failure, AppUser>>();
    final router = await _pumpFlow(tester, repository);

    await tester.tap(find.text('auth.verify_email_button'));
    await tester.tap(find.text('auth.verify_email_button'));
    await tester.pump();
    expect(repository.verifyCalls, 1);

    repository.pendingVerification!.complete(
      left(const ValidationFailure('Email is not verified yet.')),
    );
    await tester.pumpAndSettle();
    expect(
        router.routeInformationProvider.value.uri.path, AppRoutes.verifyEmail);
    await repository.dispose();
    router.dispose();
  });
}
