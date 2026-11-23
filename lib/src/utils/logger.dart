import 'dart:developer' as developer;
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// Canonical log categories for middleware and [AppLogger].
abstract final class LogCategory {
  static const app = 'APP';
  static const auth = 'AUTH';
  static const backend = 'BACKEND';
  static const database = 'DATABASE';
  static const network = 'NETWORK';
  static const provider = 'PROVIDER';
  static const token = 'TOKEN';
}

/// Thin debug-only adapter over Dart's system developer log.
/// Prefer middleware ([runTask], interceptors, observers) over calling this from services.
class AppLogger {
  /// Mirrors every debug record to stdout, so `flutter run` shows it in the
  /// terminal.
  ///
  /// [developer.log] reaches the VM service only: DevTools sees every line
  /// while the terminal sees none, which is why a `flutter run` session looks
  /// silent apart from packages that call `print` themselves. Debugging an API
  /// against a device happens in the terminal, so each record goes to both.
  ///
  /// Off under `flutter test`: the suite asserts on behaviour, not on log
  /// output, and mirroring would bury the reporter in noise. Assign to it to
  /// force either behaviour.
  static bool terminalOutput =
      kDebugMode && !Platform.environment.containsKey('FLUTTER_TEST');

  /// Frames kept when a stack trace reaches the terminal. The full trace is
  /// always in DevTools; this keeps the terminal readable.
  static const int _terminalStackFrames = 8;

  static void log(
    String message, {
    String category = 'APP',
    Map<String, Object?> context = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode) return;
    final contextText = context.isEmpty
        ? ''
        : ' | ${context.entries.map((entry) => '${entry.key}=${_redactMessage(entry.value.toString())}').join(' ')}';
    final text = _redactMessage('$message$contextText');
    developer.log(
      text,
      name: 'FlutterInit.$category',
      // Raw transport/SDK exceptions can contain request bodies, tokens or
      // document names. Log the type only, never the exception object.
      error: error?.runtimeType.toString(),
      stackTrace: stackTrace,
    );
    if (!terminalOutput) return;
    // Same redacted text as the developer log, never the raw exception.
    debugPrint(
      '[$category] $text${error == null ? '' : ' <${error.runtimeType}>'}',
    );
    if (stackTrace != null) debugPrint(_terminalTrace(stackTrace));
  }

  static String _terminalTrace(StackTrace stackTrace) {
    final frames = stackTrace.toString().trimRight().split('\n');
    final kept = frames.take(_terminalStackFrames).join('\n');
    return frames.length > _terminalStackFrames
        ? '$kept\n  … ${frames.length - _terminalStackFrames} more '
            '(full trace in DevTools)'
        : kept;
  }

  static void debug(
    String message, {
    String category = 'DEBUG',
    Map<String, Object?> context = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      message,
      category: category,
      context: context,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void info(
    String message, {
    String category = 'INFO',
    Map<String, Object?> context = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      message,
      category: category,
      context: context,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void success(
    String message, {
    String category = 'SUCCESS',
    Map<String, Object?> context = const {},
  }) {
    log(message, category: category, context: context);
  }

  static void warning(
    String message, {
    String category = 'WARNING',
    Map<String, Object?> context = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      message,
      category: category,
      context: context,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String category = 'ERROR',
    Map<String, Object?> context = const {},
  }) {
    log(
      message,
      category: category,
      context: context,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void auth(
    String message, {
    Map<String, Object?> context = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      message,
      category: LogCategory.auth,
      context: context,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void backend(
    String message, {
    Map<String, Object?> context = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      message,
      category: LogCategory.backend,
      context: context,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void database(
    String message, {
    Map<String, Object?> context = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      message,
      category: LogCategory.database,
      context: context,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void network(
    String message, {
    Map<String, Object?> context = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      message,
      category: LogCategory.network,
      context: context,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void provider(
    String message, {
    Map<String, Object?> context = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      message,
      category: LogCategory.provider,
      context: context,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void token(
    String message, {
    Map<String, Object?> context = const {},
    Object? error,
    StackTrace? stackTrace,
  }) {
    log(
      message,
      category: LogCategory.token,
      context: context,
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Keys whose value must never reach a log, in either JSON or Dart-map form.
  static const String _secretKeys =
      '(?:access_token|auth_token|api_token|plain_text_token|token|'
      'password_confirmation|current_password|password|secret)';

  /// Replaces the secret in each match while keeping group 1 — the key name —
  /// so the reader still sees *which* field was hidden.
  ///
  /// `replaceAll` takes its replacement literally in Dart: `$1` would be
  /// printed as the three characters `$1`, losing the key. Only
  /// `replaceAllMapped` substitutes a group.
  static String _redactGroup(String input, RegExp pattern, [String tail = '']) =>
      input.replaceAllMapped(
        pattern,
        (match) => '${match.group(1)}[REDACTED]$tail',
      );

  static String _redactMessage(String message) {
    var text = message;
    // `Bearer <token>` as an Authorization header value.
    text = _redactGroup(
      text,
      RegExp(r'(bearer\s+)[^\s]+', caseSensitive: false),
    );
    // Query-string and `key=value` form.
    text = _redactGroup(
      text,
      RegExp(
        r'((?:token|password|secret|api[_-]?key)=)[^&\s]+',
        caseSensitive: false,
      ),
    );
    // JSON-shaped secrets. Response bodies reach the log now, and a login
    // body carries the bearer token under one of these keys.
    text = _redactGroup(
      text,
      RegExp('("$_secretKeys"\\s*:\\s*")[^"]*"', caseSensitive: false),
      '"',
    );
    // The same keys in a Dart `Map.toString()`, which is the shape Dio hands
    // over a decoded JSON body: `{token: 9|abc, user: {...}}`.
    text = _redactGroup(
      text,
      RegExp('(\\b$_secretKeys:\\s*)[^,}\\s]+', caseSensitive: false),
    );
    return text;
  }
}

void logInfo(String msg) => AppLogger.info(msg);
void logSuccess(String msg) => AppLogger.success(msg);
void logWarning(String msg) => AppLogger.warning(msg);
void logError(String msg, [Object? error, StackTrace? stackTrace]) =>
    AppLogger.error(msg, error: error, stackTrace: stackTrace);
