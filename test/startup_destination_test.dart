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

    test('shows onboarding on first launch', () {
      final destination = _resolve();

      expect(destination, isA<StartupRoute>());
      expect((destination as StartupRoute).location, AppRoutes.onboarding);
      expect(destination.reason, 'first-launch');
    });

    test('returning guests go to login', () {
      final destination = _resolve(onboardingComplete: true);

      expect((destination as StartupRoute).location, AppRoutes.login);
      expect(destination.reason, 'returning-guest');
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

    test('authenticated candidates follow their local candidate state', () {
      const session = SessionAuthenticated(_user);
      const cases = <VerificationStatus, String>{
        VerificationStatus.unregistered: AppRoutes.candidateWelcome,
        VerificationStatus.profileIncomplete: AppRoutes.candidateProfile,
        VerificationStatus.notSubmitted: AppRoutes.verificationStatus,
        VerificationStatus.uploading: AppRoutes.verificationStatus,
        VerificationStatus.pending: AppRoutes.verificationStatus,
        VerificationStatus.rejected: AppRoutes.verificationStatus,
        VerificationStatus.blocked: AppRoutes.verificationStatus,
        VerificationStatus.approved: AppRoutes.dentalDashboard,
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

    test('device restrictions override candidate state', () {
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

        expect((destination as StartupRoute).location, AppRoutes.deviceInfo);
        expect(destination.reason, 'device-restriction');
      }
    });
  });
}
