import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/routing/route_access.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('account and learning destinations require authentication', () {
    expect(RouteAccess.requiresAuth('/profile/settings'), isTrue);
    expect(RouteAccess.requiresAuth('/profile/change-password'), isTrue);
    expect(RouteAccess.requiresAuth('/my-learning'), isTrue);
    expect(RouteAccess.requiresAuth('/certificates'), isTrue);
    expect(RouteAccess.requiresAuth('/course/1/certificate'), isTrue);
    expect(RouteAccess.requiresAuth('/'), isTrue);
    expect(RouteAccess.requiresAuth('/dental/welcome'), isFalse);
  });

  test('auth entries are excluded as return destinations', () {
    expect(RouteAccess.isAuthEntry('/login'), isTrue);
    expect(RouteAccess.isAuthEntry('/verify-email?email=a@b.com'), isTrue);
    expect(RouteAccess.isAuthEntry('/'), isFalse);
    expect(RouteAccess.isSafeReturnLocation('/profile/settings'), isTrue);
    expect(RouteAccess.isSafeReturnLocation('/login'), isFalse);
    expect(RouteAccess.isSafeReturnLocation('https://evil.example'), isFalse);
    expect(RouteAccess.isSafeReturnLocation('//evil.example'), isFalse);
  });

  test('login links preserve the destination and expiry reason', () {
    final uri = RouteAccess.loginUri(
      '/profile/settings',
      sessionExpired: true,
    );

    expect(uri.path, '/login');
    expect(uri.queryParameters['from'], '/profile/settings');
    expect(uri.queryParameters['session'], 'expired');
  });

  group('terminal destinations are protected from the session listener', () {
    test('auth-required counts as an auth entry', () {
      // Otherwise SessionListenerWrapper would bounce an expired session from
      // /auth-required to /login and lose the explanation.
      expect(RouteAccess.isAuthEntry(AppRoutes.authRequired), isTrue);
      expect(
        RouteAccess.isAuthEntry('${AppRoutes.authRequired}?expired=1'),
        isTrue,
      );
    });

    test('the two terminal account states are auth entries too', () {
      expect(RouteAccess.isAuthEntry(AppRoutes.accountSuspended), isTrue);
      expect(RouteAccess.isAuthEntry(AppRoutes.deviceLimit), isTrue);
    });

    test('none of them is ever used as a return location', () {
      for (final path in [
        AppRoutes.authRequired,
        AppRoutes.accountSuspended,
        AppRoutes.deviceLimit,
      ]) {
        expect(RouteAccess.isSafeReturnLocation(path), isFalse, reason: path);
      }
    });

    test('ordinary destinations are still safe return locations', () {
      expect(
          RouteAccess.isSafeReturnLocation(AppRoutes.academyLearning), isTrue);
    });
  });
}
