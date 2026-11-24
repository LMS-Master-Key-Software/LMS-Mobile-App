import 'package:cources/src/features/auth/domain/entities/user.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/splash/domain/startup_destination.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';

const _user = AppUser(
  id: 'user-1',
  email: 'candidate@example.com',
  name: 'Candidate',
  emailVerified: true,
);

StartupDestination _resolve({
  SessionState session = const SessionUnauthenticated(),
  bool onboardingComplete = false,
  CandidateState candidate = const CandidateState(),
}) {
  return resolveStartupDestination(
    session: session,
    onboardingComplete: onboardingComplete,
    candidate: candidate,
  );
}

void main() {
  group('resolveStartupDestination', () {
    test('waits while the session is unknown', () {
      expect(_resolve(session: const SessionUnknown()), isA<StartupWaiting>());
    });

    test('guests launch into the app shell', () {
      final destination = _resolve(session: const SessionGuest());

      expect(destination, isA<StartupRoute>());
      expect((destination as StartupRoute).location, AppRoutes.home);
    });

    test('routes unverified users to verification', () {
      final destination = _resolve(
        session: const SessionEmailUnverified(
          AppUser(
            id: 'user-1',
            email: 'waiting@example.com',
            emailVerified: false,
          ),
        ),
        onboardingComplete: true,
      );

      expect(destination, isA<StartupRoute>());
      destination as StartupRoute;
      expect(destination.location, contains(AppRoutes.verifyEmail));
      expect(destination.reason, 'email-unverified');
    });

    test('first launch without a session opens login', () {
      final destination = _resolve();

      expect(destination, isA<StartupRoute>());
      expect((destination as StartupRoute).location, AppRoutes.login);
      expect(destination.reason, 'no-session');
    });

    test('returning guests go to login', () {
      final destination = _resolve(onboardingComplete: true);

      expect((destination as StartupRoute).location, AppRoutes.login);
      expect(destination.reason, 'no-session');
    });

    test('expired sessions return to login with an explicit reason', () {
      final destination = _resolve(
        session: const SessionExpired(),
        onboardingComplete: true,
      );

      expect(destination, isA<StartupRoute>());
      destination as StartupRoute;
      expect(destination.reason, 'session-expired');
      expect(destination.location, contains(AppRoutes.login));
      expect(destination.location, contains('session=expired'));
    });

    test('authenticated candidates enter the server account-state gate', () {
      const session = SessionAuthenticated(_user);
      const cases = <VerificationStatus, String>{
        VerificationStatus.unregistered: AppRoutes.home,
        VerificationStatus.profileIncomplete: AppRoutes.home,
        VerificationStatus.notSubmitted: AppRoutes.home,
        VerificationStatus.uploading: AppRoutes.home,
        VerificationStatus.pending: AppRoutes.home,
        VerificationStatus.rejected: AppRoutes.home,
        VerificationStatus.blocked: AppRoutes.home,
        VerificationStatus.approved: AppRoutes.home,
      };

      for (final entry in cases.entries) {
        final destination = _resolve(
          session: session,
          onboardingComplete: true,
          candidate: CandidateState(status: entry.key),
        );
        expect(
          (destination as StartupRoute).location,
          entry.value,
          reason: 'unexpected startup route for ${entry.key}',
        );
      }
    });

    test('local device flags never replace the server account-state gate', () {
      for (final status in [
        DeviceStatus.mismatch,
        DeviceStatus.resetRequired,
      ]) {
        final destination = _resolve(
          session: const SessionAuthenticated(_user),
          candidate: CandidateState(
            status: VerificationStatus.approved,
            device: status,
          ),
        );

        expect((destination as StartupRoute).location, AppRoutes.home);
        expect(destination.reason, 'account-state-check');
      }
    });
  });
}
