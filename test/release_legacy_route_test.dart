import 'package:cources/src/routing/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('release deep links cannot open local marketplace mock routes', () {
    for (final path in [
      '/course/demo',
      '/course/demo/checkout',
      '/certificates',
      '/study/questions',
      '/student/exams',
      '/profile/purchases',
      '/support/feedback',
    ]) {
      expect(releaseLegacyRouteRedirect(path, debugBuild: false),
          '/status/maintenance',
          reason: path);
      expect(releaseLegacyRouteRedirect(path, debugBuild: true), isNull,
          reason: path);
    }
  });

  test('release candidate paths stay reachable', () {
    for (final path in [
      '/',
      '/login',
      '/my-learning',
      '/dental/my-level',
      '/dental/module/foundations',
      '/notifications',
      '/profile/settings',
    ]) {
      expect(releaseLegacyRouteRedirect(path, debugBuild: false), isNull,
          reason: path);
    }
  });
}
