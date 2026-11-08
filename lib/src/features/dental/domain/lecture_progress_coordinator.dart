import 'dart:async';

typedef LectureProgressPersist = Future<void> Function(
  int positionSeconds, {
  required int watchedSeconds,
  required bool completed,
});

typedef LectureProgressError = void Function(
    Object error, StackTrace stackTrace);

abstract interface class LectureProgressPendingStore {
  Future<LectureProgressSample?> read({
    required String accountId,
    required String courseId,
    required String lectureId,
  });

  Future<void> write({
    required String accountId,
    required String courseId,
    required String lectureId,
    required LectureProgressSample sample,
  });

  Future<void> deleteIfMatches({
    required String accountId,
    required String courseId,
    required String lectureId,
    required LectureProgressSample sample,
  });
}

class LectureProgressSample {
  const LectureProgressSample({
    required this.positionSeconds,
    required this.watchedSeconds,
    required this.completed,
    this.recordedAt,
  });

  final int positionSeconds;
  final int watchedSeconds;

  /// A completion request, not a local completion decision.
  final bool completed;
  final DateTime? recordedAt;

  bool hasSameProgress(LectureProgressSample other) =>
      positionSeconds == other.positionSeconds &&
      watchedSeconds == other.watchedSeconds &&
      completed == other.completed &&
      recordedAt == other.recordedAt;
}

/// Coalesces frequent playback ticks, serializes writes, and retains a failed
/// sample in an account-scoped durable outbox for later retry.
class LectureProgressCoordinator {
  LectureProgressCoordinator({
    required LectureProgressPersist persist,
    required LectureProgressError onError,
    this.pendingStore,
    this.accountId,
    this.courseId,
    this.lectureId,
    this.minimumInterval = const Duration(seconds: 15),
  })  : _persist = persist,
        _onError = onError {
    assert(
      pendingStore == null ||
          (accountId != null && courseId != null && lectureId != null),
      'A durable progress store requires account, course, and lecture IDs.',
    );
  }

  final LectureProgressPersist _persist;
  final LectureProgressError _onError;
  final LectureProgressPendingStore? pendingStore;
  final String? accountId;
  final String? courseId;
  final String? lectureId;
  final Duration minimumInterval;

  Timer? _timer;
  Timer? _storeTimer;
  LectureProgressSample? _pending;
  LectureProgressSample? _lastPersisted;
  Future<void>? _inFlight;
  Future<void> _storeWrites = Future<void>.value();
  DateTime? _lastSuccessAt;
  bool _closing = false;
  bool _closed = false;
  bool _flushFailed = false;
  Object? _storeFailure;

  bool get hasPending => _pending != null;
  LectureProgressSample? get pendingSample => _pending;

  Future<void> restorePending() async {
    final store = pendingStore;
    final key = _storeKey;
    if (store == null || key == null || _pending != null) return;
    try {
      final sample = await store.read(
        accountId: key.$1,
        courseId: key.$2,
        lectureId: key.$3,
      );
      if (sample == null || _closed) return;
      _pending = sample;
    } catch (error, stackTrace) {
      _onError(error, stackTrace);
      _flushFailed = true;
    }
  }

  Future<void> reconcile({
    required int serverPositionSeconds,
    required int? serverWatchedSeconds,
    required bool serverCompleted,
    required DateTime? serverUpdatedAt,
  }) async {
    final pending = _pending;
    if (pending == null) return;

    final serverIsNewer = serverUpdatedAt != null &&
        pending.recordedAt != null &&
        !serverUpdatedAt.isBefore(pending.recordedAt!);
    final serverHasCaughtUp =
        serverPositionSeconds >= pending.positionSeconds &&
            serverWatchedSeconds != null &&
            serverWatchedSeconds >= pending.watchedSeconds;

    if (serverCompleted || serverIsNewer || serverHasCaughtUp) {
      await _acknowledge(pending);
      return;
    }

    final sample = LectureProgressSample(
      positionSeconds: serverPositionSeconds > pending.positionSeconds
          ? serverPositionSeconds
          : pending.positionSeconds,
      watchedSeconds: (serverWatchedSeconds ?? 0) > pending.watchedSeconds
          ? serverWatchedSeconds!
          : pending.watchedSeconds,
      completed: pending.completed,
      recordedAt: pending.recordedAt,
    );
    _pending = sample;
    _enqueueStoreWrite(sample);
  }

  void record(
    int positionSeconds, {
    int? watchedSeconds,
    bool completed = false,
    bool flush = false,
  }) {
    if (_closing || _closed || positionSeconds < 0) return;
    final previous = _pending;
    _pending = LectureProgressSample(
      positionSeconds: positionSeconds,
      watchedSeconds:
          (watchedSeconds ?? previous?.watchedSeconds ?? 0).clamp(0, 1 << 30),
      completed: completed || (previous?.completed ?? false),
      recordedAt: DateTime.now().toUtc(),
    );
    if (flush) {
      unawaited(flushPending());
    } else {
      _scheduleFlush();
      _scheduleStoreWrite();
    }
  }

  void _scheduleFlush() {
    _timer?.cancel();
    final elapsed = _lastSuccessAt == null
        ? minimumInterval
        : DateTime.now().difference(_lastSuccessAt!);
    final delay =
        elapsed >= minimumInterval ? Duration.zero : minimumInterval - elapsed;
    _timer = Timer(delay, () => unawaited(flushPending()));
  }

  Future<void> flushPending() async {
    if (_closed) return;
    _timer?.cancel();
    _timer = null;
    final running = _inFlight;
    if (running != null) {
      await running;
      if (_pending != null) await flushPending();
      return;
    }
    if (_pending == null) return;

    _flushFailed = false;
    _enqueueStoreWrite(_pending!);
    await _storeWrites;
    if (_storeFailure != null) {
      _flushFailed = true;
      return;
    }
    final task = _drain();
    _inFlight = task;
    try {
      await task;
    } finally {
      _inFlight = null;
    }
    if (_pending != null && !_closing && !_flushFailed) _scheduleFlush();
  }

  Future<void> _drain() async {
    while (_pending != null && !_closed) {
      _enqueueStoreWrite(_pending!);
      await _storeWrites;
      if (_storeFailure != null) {
        _flushFailed = true;
        return;
      }
      // `_pending` is re-read after the await above: a concurrent reconcile or
      // close can clear it while the store write is in flight.
      final sample = _pending;
      if (sample == null) return;
      _pending = null;
      if (_lastPersisted?.positionSeconds == sample.positionSeconds &&
          _lastPersisted?.watchedSeconds == sample.watchedSeconds &&
          (_lastPersisted?.completed ?? false) == sample.completed) {
        await _acknowledge(sample);
        continue;
      }
      try {
        await _persist(
          sample.positionSeconds,
          watchedSeconds: sample.watchedSeconds,
          completed: sample.completed,
        );
        await _acknowledge(sample);
        _lastPersisted = sample;
        _lastSuccessAt = DateTime.now();
      } catch (error, stackTrace) {
        final newer = _pending;
        final retry = LectureProgressSample(
          positionSeconds: newer?.positionSeconds ?? sample.positionSeconds,
          watchedSeconds: newer?.watchedSeconds ?? sample.watchedSeconds,
          completed: sample.completed || (newer?.completed ?? false),
          recordedAt: newer?.recordedAt ?? sample.recordedAt,
        );
        _pending = retry;
        _enqueueStoreWrite(retry);
        await _storeWrites;
        _onError(error, stackTrace);
        _flushFailed = true;
        return;
      }
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closing = true;
    _timer?.cancel();
    _storeTimer?.cancel();
    _timer = null;
    _storeTimer = null;
    await flushPending();
    _closed = true;
  }

  (String, String, String)? get _storeKey {
    final account = accountId;
    final course = courseId;
    final lecture = lectureId;
    if (account == null || course == null || lecture == null) return null;
    return (account, course, lecture);
  }

  void _enqueueStoreWrite(LectureProgressSample sample) {
    final store = pendingStore;
    final key = _storeKey;
    if (store == null || key == null) return;
    _storeFailure = null;
    _storeWrites = _storeWrites.then((_) async {
      await store.write(
        accountId: key.$1,
        courseId: key.$2,
        lectureId: key.$3,
        sample: sample,
      );
    }).catchError((Object error, StackTrace stackTrace) {
      _storeFailure = error;
      _onError(error, stackTrace);
    });
  }

  void _scheduleStoreWrite() {
    if (pendingStore == null) return;
    _storeTimer?.cancel();
    _storeTimer = Timer(const Duration(seconds: 5), () {
      _storeTimer = null;
      final sample = _pending;
      if (sample != null && !_closed) _enqueueStoreWrite(sample);
    });
  }

  Future<void> _acknowledge(LectureProgressSample sample) async {
    final store = pendingStore;
    final key = _storeKey;
    if (store == null || key == null) {
      if (_pending?.hasSameProgress(sample) ?? false) _pending = null;
      return;
    }
    _storeFailure = null;
    _storeWrites = _storeWrites
        .then((_) => store.deleteIfMatches(
              accountId: key.$1,
              courseId: key.$2,
              lectureId: key.$3,
              sample: sample,
            ))
        .catchError((Object error, StackTrace stackTrace) {
      _storeFailure = error;
      _onError(error, stackTrace);
    });
    await _storeWrites;
    if (_storeFailure != null) throw _storeFailure!;
    if (_pending?.hasSameProgress(sample) ?? false) _pending = null;
  }
}
