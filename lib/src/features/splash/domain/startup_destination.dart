import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/routing/route_access.dart';

/// Result of resolving the first route after launch.
sealed class StartupDestination {
  const StartupDestination();
}

/// Session or local state is still loading; keep the splash visible.
final class StartupWaiting extends StartupDestination {
  const StartupWaiting();
}

/// Navigate to [location] once the launch animation can finish.
final class StartupRoute extends StartupDestination {
  const StartupRoute(this.location, {required this.reason});

  final String location;
  final String reason;
}

/// Resolves the cold-start route without performing navigation.
///
/// Candidate state is only used after the session is authenticated. Candidate
/// data is currently local/demo data, so callers must not treat this as server
/// authorization.
StartupDestination resolveStartupDestination({
  required SessionState session,
  required bool onboardingComplete,
  required CandidateState candidate,
}) {
  return switch (session) {
    SessionUnknown() => const StartupWaiting(),
    SessionEmailUnverified(:final user) => StartupRoute(
        RouteAccess.verifyEmailUri(user.email).toString(),
        reason: 'email-unverified',
      ),
    SessionUnauthenticated() => onboardingComplete
        ? const StartupRoute(AppRoutes.login, reason: 'returning-guest')
        : const StartupRoute(AppRoutes.onboarding, reason: 'first-launch'),
    SessionExpired() => StartupRoute(
        RouteAccess.loginUri(AppRoutes.home, sessionExpired: true).toString(),
        reason: 'session-expired',
      ),
    SessionAuthenticated() => _resolveCandidateDestination(candidate),
  };
}

StartupDestination _resolveCandidateDestination(CandidateState candidate) {
  if (candidate.device == DeviceStatus.mismatch ||
      candidate.device == DeviceStatus.resetRequired) {
    return const StartupRoute(
      AppRoutes.deviceInfo,
      reason: 'device-restriction',
    );
  }

  return switch (candidate.status) {
    VerificationStatus.unregistered => const StartupRoute(
        AppRoutes.candidateWelcome,
        reason: 'candidate-registration',
      ),
    VerificationStatus.profileIncomplete => const StartupRoute(
        AppRoutes.candidateProfile,
        reason: 'candidate-profile-incomplete',
      ),
    VerificationStatus.notSubmitted ||
    VerificationStatus.uploading ||
    VerificationStatus.pending ||
    VerificationStatus.rejected ||
    VerificationStatus.blocked =>
      const StartupRoute(
        AppRoutes.verificationStatus,
        reason: 'candidate-verification',
      ),
    VerificationStatus.approved => const StartupRoute(
        AppRoutes.dentalDashboard,
        reason: 'candidate-dashboard',
      ),
  };
}
