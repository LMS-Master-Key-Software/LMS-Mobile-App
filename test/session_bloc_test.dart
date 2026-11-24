import 'dart:async';

import 'package:cources/src/features/auth/data/guest_mode_preferences.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

void main() {
  group('SessionBloc', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('restores a verified session', () async {
      final repository = FakeAuthRepository()..restoredUser = verifiedUser;
      final bloc = SessionBloc(repository: repository);
      addTearDown(() async {
        await bloc.close();
        await repository.dispose();
      });

      final state = await bloc.stream
          .firstWhere((state) => state is SessionAuthenticated);

      expect((state as SessionAuthenticated).user.email, verifiedUser.email);
    });

    test('explicitly unverified users get the verification state', () async {
      final repository = FakeAuthRepository()..restoredUser = unverifiedUser;
      final bloc = SessionBloc(repository: repository);
      addTearDown(() async {
        await bloc.close();
        await repository.dispose();
      });

      final state = await bloc.stream
          .firstWhere((state) => state is SessionEmailUnverified);

      expect((state as SessionEmailUnverified).user.email, 'new@example.com');
    });

    test('missing or failed session restore is unauthenticated', () async {
      final repository = FakeAuthRepository()..restoreFails = true;
      final bloc = SessionBloc(repository: repository);
      addTearDown(() async {
        await bloc.close();
        await repository.dispose();
      });

      final state = await bloc.stream
          .firstWhere((state) => state is SessionUnauthenticated);

      expect(state, isA<SessionUnauthenticated>());
    });

    test('auth stream changes session state', () async {
      final repository = FakeAuthRepository()..restoredUser = verifiedUser;
      final bloc = SessionBloc(repository: repository);
      addTearDown(() async {
        await bloc.close();
        await repository.dispose();
      });

      await bloc.stream.firstWhere((state) => state is SessionAuthenticated);

      final unverifiedFuture =
          bloc.stream.firstWhere((state) => state is SessionEmailUnverified);
      await repository.emitAuthState(unverifiedUser);
      final unverified = await unverifiedFuture;
      expect(
        (unverified as SessionEmailUnverified).user.emailVerified,
        isFalse,
      );

      final signedOutFuture =
          bloc.stream.firstWhere((state) => state is SessionUnauthenticated);
      await repository.emitAuthState(null);
      await signedOutFuture;
    });

    test('logout clears the local session and cancels the stream', () async {
      final repository = FakeAuthRepository()..restoredUser = verifiedUser;
      final bloc = SessionBloc(repository: repository);
      addTearDown(() async {
        await bloc.close();
        await repository.dispose();
      });

      await bloc.stream.firstWhere((state) => state is SessionAuthenticated);
      final signedOutFuture =
          bloc.stream.firstWhere((state) => state is SessionUnauthenticated);

      bloc.add(const SessionLogoutRequested());
      await signedOutFuture;

      expect(repository.logoutCalls, 1);
      expect(bloc.state, isA<SessionUnauthenticated>());
    });

    test('a rejected server session becomes expired and is not overwritten',
        () async {
      final expiry = StreamController<void>.broadcast();
      final repository = FakeAuthRepository()..restoredUser = verifiedUser;
      final bloc = SessionBloc(
        repository: repository,
        expiryEvents: expiry.stream,
      );
      addTearDown(() async {
        await bloc.close();
        await repository.dispose();
        await expiry.close();
      });

      await bloc.stream.firstWhere((state) => state is SessionAuthenticated);

      final expiredFuture =
          bloc.stream.firstWhere((state) => state is SessionExpired);
      expiry.add(null);
      await expiredFuture;

      await repository.emitAuthState(null);
      expect(bloc.state, isA<SessionExpired>());
      expect(bloc.state.isExpired, isTrue);
      expect(bloc.state.userOrNull, isNull);
    });

    test('a visitor who chose guest mode browses instead of signing in',
        () async {
      final repository = FakeAuthRepository();
      final bloc = SessionBloc(repository: repository);
      addTearDown(() async {
        await bloc.close();
        await repository.dispose();
      });

      await bloc.stream.firstWhere((state) => state is SessionUnauthenticated);

      final guestFuture = bloc.stream.firstWhere((state) => state is SessionGuest);
      bloc.add(const SessionGuestRequested());
      await guestFuture;

      expect(bloc.state.isGuest, isTrue);
      expect(bloc.state.userOrNull, isNull);
      expect(await GuestModePreferences().isActive(), isTrue);
    });

    test('a stored guest choice survives a restart', () async {
      SharedPreferences.setMockInitialValues(
        {GuestModePreferences.storageKey: true},
      );
      final repository = FakeAuthRepository();
      final bloc = SessionBloc(repository: repository);
      addTearDown(() async {
        await bloc.close();
        await repository.dispose();
      });

      final state = await bloc.stream.firstWhere((state) => state is SessionGuest);

      expect(state.isGuest, isTrue);
    });

    test('signing out of guest mode drops the stored choice', () async {
      SharedPreferences.setMockInitialValues(
        {GuestModePreferences.storageKey: true},
      );
      final repository = FakeAuthRepository();
      final bloc = SessionBloc(repository: repository);
      addTearDown(() async {
        await bloc.close();
        await repository.dispose();
      });

      await bloc.stream.firstWhere((state) => state is SessionGuest);

      final signedOut =
          bloc.stream.firstWhere((state) => state is SessionUnauthenticated);
      bloc.add(const SessionLogoutRequested());
      await signedOut;

      expect(await GuestModePreferences().isActive(), isFalse);
    });

    test('session refresh picks up a verified server state', () async {
      final repository = FakeAuthRepository();
      final bloc = SessionBloc(repository: repository);
      addTearDown(() async {
        await bloc.close();
        await repository.dispose();
      });

      await bloc.stream.firstWhere((state) => state is SessionUnauthenticated);

      repository.restoredUser = verifiedUser;
      final verifiedFuture =
          bloc.stream.firstWhere((state) => state is SessionAuthenticated);
      bloc.add(const SessionRefreshRequested());
      await verifiedFuture;
      expect(bloc.state, isA<SessionAuthenticated>());
    });
  });
}
