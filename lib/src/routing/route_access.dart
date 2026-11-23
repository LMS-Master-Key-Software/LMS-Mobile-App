import 'app_routes.dart';

/// Central route policy for authentication-only destinations.
///
/// Candidate welcome remains public. Protected content still
/// requires server authorization beyond these client-side route checks.
abstract final class RouteAccess {
  static const List<String> _protectedPrefixes = <String>[
    '/profile',
    '/my-learning',
    '/certificates',
    '/certificate/',
  ];

  static bool requiresAuth(String locationOrPath) {
    final path = pathOf(locationOrPath);
    return path == AppRoutes.home ||
        path.endsWith('/certificate') ||
        _protectedPrefixes.any(
          (prefix) => path == prefix || path.startsWith('$prefix/'),
        );
  }

  static bool isAuthEntry(String locationOrPath) {
    final path = pathOf(locationOrPath);
    return path == AppRoutes.onboarding ||
        path == AppRoutes.splash ||
        path == AppRoutes.login ||
        path == AppRoutes.forgotPassword ||
        path == AppRoutes.verifyEmail ||
        path == AppRoutes.resetPassword ||
        // Destinations the session listener must not redirect away from.
        // `/auth-required` is itself where an expired session is sent, and
        // the two terminal account states are decided by the backend, not by
        // local session state.
        path == AppRoutes.authRequired ||
        path == AppRoutes.accountSuspended ||
        path == AppRoutes.deviceLimit;
  }

  static bool isSafeReturnLocation(String? location) {
    if (location == null || location.trim().isEmpty) return false;
    final uri = Uri.tryParse(location);
    if (uri == null || !uri.path.startsWith('/')) return false;
    if (uri.path.startsWith('//')) return false;
    return !isAuthEntry(uri.toString());
  }

  static Uri loginUri(String location, {bool sessionExpired = false}) {
    return Uri(
      path: AppRoutes.login,
      queryParameters: {
        'from': location,
        if (sessionExpired) 'session': 'expired',
      },
    );
  }

  static Uri authRequiredUri(String location, {bool sessionExpired = false}) {
    return Uri(
      path: AppRoutes.authRequired,
      queryParameters: {
        if (isSafeReturnLocation(location)) 'from': location,
        if (sessionExpired) 'expired': '1',
      },
    );
  }

  static Uri verifyEmailUri(String email, {String? returnTo}) {
    return Uri(
      path: AppRoutes.verifyEmail,
      queryParameters: {
        if (email.isNotEmpty) 'email': email,
        if (returnTo != null && isSafeReturnLocation(returnTo))
          'from': returnTo,
      },
    );
  }

  static String pathOf(String locationOrPath) {
    final uri = Uri.tryParse(locationOrPath);
    return uri?.path ?? locationOrPath;
  }
}
