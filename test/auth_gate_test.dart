import 'dart:async';

import 'package:cources/src/features/auth/data/guest_mode_preferences.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/auth/presentation/widgets/auth_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

void main() {
  // SessionBloc reads the stored guest-mode choice before resolving the
  // session; without a mock store that read never answers under test.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Widget buildApp({
    required FakeAuthRepository repository,
    required GoRouter router,
    Stream<void>? expiryEvents,
  }) {
    return BlocProvider<SessionBloc>(
      create: (_) => SessionBloc(
        repository: repository,
        expiryEvents: expiryEvents,
      ),
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        child: MaterialApp.router(routerConfig: router),
      ),
    );
  }

  GoRouter buildRouter({
    ValueChanged<Uri>? onLogin,
    ValueChanged<Uri>? onAuthRequired,
  }) {
    return GoRouter(
      initialLocation: '/protected',
      routes: [
        GoRoute(
          path: '/protected',
          builder: (context, state) => AuthGate(
            location: state.uri.toString(),
            child: const Text('protected content'),
          ),
        ),
        GoRoute(
          path: '/video',
          builder: (context, state) => AuthGate(
            location: state.uri.toString(),
            allowGuest: false,
            child: const Text('video content'),
          ),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) {
            onLogin?.call(state.uri);
            return const Text('login screen');
          },
        ),
        GoRoute(
          path: '/verify-email',
          builder: (context, state) => const Text('verify screen'),
        ),
        GoRoute(
          path: '/auth-required',
          builder: (context, state) {
            onAuthRequired?.call(state.uri);
            return const Text('auth required screen');
          },
        ),
      ],
    );
  }

  testWidgets('unauthenticated account routes redirect to login',
      (tester) async {
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    final router = buildRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(buildApp(repository: repository, router: router));
    await tester.pumpAndSettle();

    expect(find.text('login screen'), findsOneWidget);
    expect(find.text('protected content'), findsNothing);
  });

  testWidgets('guests browse protected content', (tester) async {
    SharedPreferences.setMockInitialValues(
      {GuestModePreferences.storageKey: true},
    );
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    final router = buildRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(buildApp(repository: repository, router: router));
    await tester.pumpAndSettle();

    expect(find.text('protected content'), findsOneWidget);
  });

  testWidgets('guests are refused video and sent to the sign-in prompt',
      (tester) async {
    SharedPreferences.setMockInitialValues(
      {GuestModePreferences.storageKey: true},
    );
    final repository = FakeAuthRepository();
    addTearDown(repository.dispose);
    Uri? authRequired;
    final router = buildRouter(onAuthRequired: (uri) => authRequired = uri);
    addTearDown(router.dispose);

    await tester.pumpWidget(buildApp(repository: repository, router: router));
    await tester.pumpAndSettle();

    router.go('/video');
    await tester.pumpAndSettle();

    expect(find.text('video content'), findsNothing);
    expect(find.text('auth required screen'), findsOneWidget);
    expect(authRequired?.queryParameters['from'], '/video');
  });

  testWidgets('verified users see protected content', (tester) async {
    final repository = FakeAuthRepository()..restoredUser = verifiedUser;
    addTearDown(repository.dispose);
    final router = buildRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(buildApp(repository: repository, router: router));
    await tester.pumpAndSettle();

    expect(find.text('protected content'), findsOneWidget);
  });

  testWidgets('unverified users are sent to email verification',
      (tester) async {
    final repository = FakeAuthRepository()..restoredUser = unverifiedUser;
    addTearDown(repository.dispose);
    final router = buildRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(buildApp(repository: repository, router: router));
    await tester.pumpAndSettle();

    expect(find.text('verify screen'), findsOneWidget);
  });

  testWidgets('expired sessions return to auth required with a safe path',
      (tester) async {
    final expiry = StreamController<void>.broadcast();
    final repository = FakeAuthRepository()..restoredUser = verifiedUser;
    Uri? authRequiredUri;
    addTearDown(() async {
      await repository.dispose();
      await expiry.close();
    });
    final router = buildRouter(
      onAuthRequired: (uri) => authRequiredUri = uri,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      buildApp(
        repository: repository,
        router: router,
        expiryEvents: expiry.stream,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('protected content'), findsOneWidget);

    expiry.add(null);
    await tester.pumpAndSettle();

    expect(find.text('auth required screen'), findsOneWidget);
    expect(find.text('protected content'), findsNothing);
    expect(authRequiredUri?.path, '/auth-required');
    expect(authRequiredUri?.queryParameters['from'], '/protected');
    expect(authRequiredUri?.queryParameters['expired'], '1');
  });
}
