import 'package:cources/src/utils/logger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// `AppLogger` now mirrors records to stdout so `flutter run` shows them in
/// the terminal. That puts HTTP response bodies on screen, so the redaction
/// is no longer cosmetic — these tests pin it.
void main() {
  late List<String> printed;
  late DebugPrintCallback originalPrint;
  late bool originalTerminalOutput;

  setUp(() {
    printed = [];
    originalPrint = debugPrint;
    originalTerminalOutput = AppLogger.terminalOutput;
    // The mirror is off under `flutter test` by design; turn it on to assert
    // on exactly what a terminal would receive.
    AppLogger.terminalOutput = true;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) printed.add(message);
    };
  });

  tearDown(() {
    debugPrint = originalPrint;
    AppLogger.terminalOutput = originalTerminalOutput;
  });

  String output() => printed.join('\n');

  test('is silent under flutter test unless explicitly enabled', () {
    AppLogger.terminalOutput = false;
    AppLogger.network('HTTP request started', context: {'url': '/v1/me'});
    expect(printed, isEmpty);
  });

  test('prints the category, message and context', () {
    AppLogger.network(
      'HTTP response received',
      context: {'method': 'GET', 'url': '/v1/me', 'statusCode': 200},
    );

    expect(output(), contains('[NETWORK]'));
    expect(output(), contains('HTTP response received'));
    expect(output(), contains('method=GET'));
    expect(output(), contains('url=/v1/me'));
    expect(output(), contains('statusCode=200'));
  });

  test('logs the exception type, never the exception itself', () {
    AppLogger.error(
      'HTTP request failed',
      error: const FormatException('token=super-secret-value'),
    );

    expect(output(), contains('<FormatException>'));
    expect(output(), isNot(contains('super-secret-value')));
  });

  group('redaction', () {
    test('strips a JSON bearer token from a response body', () {
      AppLogger.network('HTTP response failed', context: {
        'body': '{"token":"9|abcdEFGH","user":{"id":"7","email":"a@b.test"}}',
      });

      expect(output(), isNot(contains('9|abcdEFGH')));
      expect(output(), contains('[REDACTED]'));
      // Everything useful for debugging survives.
      expect(output(), contains('a@b.test'));
      expect(output(), contains('"id":"7"'));
    });

    test('strips every secret-bearing JSON key the API uses', () {
      for (final key in [
        'access_token',
        'auth_token',
        'api_token',
        'plain_text_token',
        'token',
        'password',
        'password_confirmation',
        'current_password',
        'secret',
      ]) {
        for (final body in ['{"$key":"leaked"}', '{$key: leaked}']) {
          printed = [];
          AppLogger.network('body', context: {'body': body});
          expect(output(), isNot(contains('leaked')), reason: '$key / $body');
        }
      }
    });

    test('strips secrets from a Dart map body, the shape Dio hands over', () {
      AppLogger.network('HTTP response failed', context: {
        'body': '{token: 9|abcdEFGH, user: {id: 7, email: a@b.test}}',
      });

      expect(output(), isNot(contains('9|abcdEFGH')));
      expect(output(), contains('[REDACTED]'));
      expect(output(), contains('a@b.test'));
    });

    test('keeps non-secret context keys intact', () {
      AppLogger.network('HTTP request failed', context: {
        'statusCode': 404,
        'durationMs': 16,
        'type': 'badResponse',
      });

      expect(output(), contains('statusCode=404'));
      expect(output(), contains('durationMs=16'));
      expect(output(), contains('type=badResponse'));
      expect(output(), isNot(contains('[REDACTED]')));
    });

    test('strips an Authorization header value and query secrets', () {
      AppLogger.network(
        'Bearer 9|abcdEFGH',
        context: {'url': 'https://api.test/v1/me?api_key=zzz&page=2'},
      );

      expect(output(), isNot(contains('9|abcdEFGH')));
      expect(output(), isNot(contains('zzz')));
      expect(output(), contains('page=2'));
    });

    test('keeps the key name so the reader knows what was hidden', () {
      // `replaceAll` takes `$1` literally in Dart, which used to print the
      // characters `$1` and destroy the key name. Only `replaceAllMapped`
      // substitutes the group.
      AppLogger.network('Bearer 9|abcdEFGH', context: {
        'json': '{"token":"9|abcdEFGH"}',
        'map': '{token: 9|abcdEFGH}',
        'query': 'api_key=zzz',
      });

      expect(output(), isNot(contains(r'$1')));
      expect(output(), contains('Bearer [REDACTED]'));
      expect(output(), contains('"token":"[REDACTED]"'));
      expect(output(), contains('{token: [REDACTED]}'));
      expect(output(), contains('api_key=[REDACTED]'));
    });
  });

  test('truncates a long stack trace and says where the rest is', () {
    AppLogger.error(
      'boom',
      stackTrace: StackTrace.fromString(
        List.generate(30, (index) => '#$index  frame').join('\n'),
      ),
    );

    expect(output(), contains('#0  frame'));
    expect(output(), contains('#7  frame'));
    expect(output(), isNot(contains('#8  frame')));
    expect(output(), contains('22 more'));
    expect(output(), contains('DevTools'));
  });
}
