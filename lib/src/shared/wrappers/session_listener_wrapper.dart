import 'package:cources/src/imports/core_imports.dart';
import 'package:cources/src/imports/packages_imports.dart';

import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/routing/route_access.dart';

/// Keeps routing in sync with session changes without forcing guest users
/// through onboarding or authenticated users back to Home.
class SessionListenerWrapper extends StatelessWidget {
  final Widget child;
  const SessionListenerWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<SessionBloc, SessionState>(
      listenWhen: (prev, next) => prev.runtimeType != next.runtimeType,
      listener: (context, state) {
        final current = appRouter.routerDelegate.currentConfiguration.uri;
        final location = current.toString();
        final path = RouteAccess.pathOf(location);

        // Launch and onboarding own their own exit transitions. Redirecting
        // from these routes would skip the first-run flow or create loops.
        if (path == AppRoutes.splash || path == AppRoutes.onboarding) return;

        final returnTo = current.queryParameters['from'];

        switch (state) {
          case SessionUnknown():
            break;
          case SessionGuest():
            // Guest browsing is a destination of its own: nothing to redirect,
            // and the gates on protected routes do the refusing.
            break;
          case SessionEmailUnverified(:final user):
            if (RouteAccess.pathOf(location) == AppRoutes.verifyEmail) return;
            appRouter.go(
              RouteAccess.verifyEmailUri(
                user.email,
                returnTo: RouteAccess.isSafeReturnLocation(returnTo)
                    ? returnTo
                    : RouteAccess.requiresAuth(location)
                        ? location
                        : null,
              ).toString(),
            );
          case SessionAuthenticated():
            // VerifyEmailScreen waits for the refreshed session before
            // choosing the candidate's next onboarding/approval route.
            if (path == AppRoutes.verifyEmail) return;
            if (!RouteAccess.isAuthEntry(location)) return;
            appRouter.go(
              RouteAccess.isSafeReturnLocation(returnTo)
                  ? returnTo!
                  : AppRoutes.home,
            );
          case SessionUnauthenticated():
            if (!RouteAccess.requiresAuth(location)) return;
            appRouter.go(RouteAccess.loginUri(location).toString());
          case SessionExpired():
            if (RouteAccess.isAuthEntry(location)) return;
            appRouter.go(
              RouteAccess.loginUri(
                RouteAccess.isSafeReturnLocation(location)
                    ? location
                    : AppRoutes.home,
                sessionExpired: true,
              ).toString(),
            );
        }
      },
      child: child,
    );
  }
}
