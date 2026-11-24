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
    SessionUnauthenticated() =>
      const StartupRoute(AppRoutes.login, reason: 'no-session'),
    // The visitor already chose to browse without an account; launching back
    // into the sign-in screen would discard that choice on every cold start.
    SessionGuest() => const StartupRoute(AppRoutes.home, reason: 'guest-mode'),
    SessionExpired() => StartupRoute(
        RouteAccess.loginUri(AppRoutes.home, sessionExpired: true).toString(),
        reason: 'session-expired',
      ),
    SessionAuthenticated() =>
      const StartupRoute(AppRoutes.home, reason: 'account-state-check'),
  };
}
