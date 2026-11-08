import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:fpdart/fpdart.dart';

import '../../utils/failure.dart';
import '../../utils/typedefs.dart';

/// Which behaviour a mock endpoint should simulate.
///
/// Mock repositories read this so one code path can exercise every state the
/// real API can produce.
enum MockBehavior {
  /// Serve the happy-path fixture.
  success,

  /// Serve `_empty_list.json`.
  emptyList,

  /// 403 with `CONTENT_LOCKED`.
  locked,

  /// 403 with `DEVICE_SESSION_CONFLICT`.
  deviceConflict,

  /// 422 with a Laravel validation bag.
  validationError,

  /// No connectivity.
  networkError,

  /// 500.
  serverError,

  /// Happy path, but after a long delay.
  slow;

  static MockBehavior parse(String? value) => switch (value) {
        'empty' => MockBehavior.emptyList,
        'locked' => MockBehavior.locked,
        'device_conflict' => MockBehavior.deviceConflict,
        'validation' => MockBehavior.validationError,
        'network' => MockBehavior.networkError,
        'server' => MockBehavior.serverError,
        'slow' => MockBehavior.slow,
        _ => MockBehavior.success,
      };
}

/// Serves JSON fixtures that match the proposed API contract exactly.
///
/// Mock data is unreachable in release builds: [MockApi.isAvailable] is false
/// when [kReleaseMode] is set, and every call fails closed in that case. The
/// repositories are selected by `AppConfig.apiRuntime.mode`, which itself can
/// never resolve to mock in a release build.
class MockApi {
  MockApi({
    AssetBundle? bundle,
    this.latency = const Duration(milliseconds: 350),
    this.slowLatency = const Duration(seconds: 4),
  }) : _bundle = bundle;

  final AssetBundle? _bundle;
  final Duration latency;
  final Duration slowLatency;

  AssetBundle get _assets => _bundle ?? rootBundle;

  static const assetRoot = 'assets/mock_api';

  /// Behaviour override applied to every endpoint, from
  /// `--dart-define=MOCK_BEHAVIOR=locked` (debug builds only).
  static final MockBehavior globalBehavior = MockBehavior.parse(
    const String.fromEnvironment('MOCK_BEHAVIOR').trim().toLowerCase(),
  );

  /// Mock content is a development affordance and must never ship.
  static bool get isAvailable => !kReleaseMode;

  final Map<String, Object?> _cache = {};

  /// Reads [fixture] (without the `.json` suffix) and decodes it.
  FutureEither<Object?> read(
    String fixture, {
    MockBehavior? behavior,
  }) async {
    if (!isAvailable) {
      return left(const BackendUnavailableFailure(
          'Mock content is not available in this build.'));
    }
    final effective = behavior ?? globalBehavior;
    switch (effective) {
      case MockBehavior.networkError:
        await Future<void>.delayed(latency);
        return left(const NetworkFailure(
            'Unable to reach the server. Check your connection and try again.'));
      case MockBehavior.serverError:
        await Future<void>.delayed(latency);
        return left(const ServerFailure(
            'The server could not complete the request. Try again later.'));
      case MockBehavior.locked:
        return _failureFromFixture(
            '_error_403_locked', (message) => ForbiddenFailure(message));
      case MockBehavior.deviceConflict:
        return _failureFromFixture(
            '_error_403_device', (message) => ForbiddenFailure(message));
      case MockBehavior.validationError:
        return _failureFromFixture(
            '_error_422_validation', (message) => ValidationFailure(message));
      case MockBehavior.emptyList:
        return _load('_empty_list', latency);
      case MockBehavior.slow:
        return _load(fixture, slowLatency);
      case MockBehavior.success:
        return _load(fixture, latency);
    }
  }

  Future<Either<Failure, Object?>> _load(String fixture, Duration delay) async {
    await Future<void>.delayed(delay);
    try {
      final cached = _cache[fixture];
      if (cached != null) return right(cached);
      final raw = await _assets.loadString('$assetRoot/$fixture.json');
      final decoded = jsonDecode(raw);
      _cache[fixture] = decoded;
      return right(decoded);
    } catch (error, stackTrace) {
      return left(Failure.fromException(
        ServerFailure('Mock fixture "$fixture" could not be read.',
            error: error),
        stackTrace,
      ));
    }
  }

  Future<Either<Failure, Object?>> _failureFromFixture(
    String fixture,
    Failure Function(String message) build,
  ) async {
    await Future<void>.delayed(latency);
    final result = await _load(fixture, Duration.zero);
    return result.fold(left, (body) {
      final message = body is Map && body['message'] is String
          ? body['message'] as String
          : 'The request could not be completed.';
      return left(build(message));
    });
  }
}
