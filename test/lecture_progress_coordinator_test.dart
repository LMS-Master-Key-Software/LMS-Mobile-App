import 'dart:async';

import 'package:cources/src/features/dental/domain/lecture_progress_coordinator.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryProgressStore implements LectureProgressPendingStore {
  final Map<String, LectureProgressSample> samples = {};

  String _key(String accountId, String courseId, String lectureId) =>
      '$accountId/$courseId/$lectureId';

  @override
  Future<LectureProgressSample?> read({
    required String accountId,
    required String courseId,
    required String lectureId,
  }) async =>
      samples[_key(accountId, courseId, lectureId)];

  @override
  Future<void> write({
    required String accountId,
    required String courseId,
    required String lectureId,
    required LectureProgressSample sample,
  }) async {
    samples[_key(accountId, courseId, lectureId)] = sample;
  }

  @override
  Future<void> deleteIfMatches({
    required String accountId,
    required String courseId,
    required String lectureId,
    required LectureProgressSample sample,
  }) async {
    final key = _key(accountId, courseId, lectureId);
    if (samples[key]?.hasSameProgress(sample) ?? false) samples.remove(key);
  }
}

LectureProgressCoordinator _coordinator({
  required _MemoryProgressStore store,
  required String accountId,
  required LectureProgressPersist persist,
  LectureProgressError onError = _ignoreError,
}) =>
    LectureProgressCoordinator(
      accountId: accountId,
      courseId: 'course-a',
      lectureId: 'lecture-a',
      pendingStore: store,
      minimumInterval: const Duration(hours: 1),
      persist: persist,
      onError: onError,
    );

void _ignoreError(Object _, StackTrace __) {}

void main() {
  test('coalesces frequent ticks to the latest position', () async {
    final saved = <LectureProgressSample>[];
    final coordinator = LectureProgressCoordinator(
      minimumInterval: const Duration(hours: 1),
      persist: (position, {required watchedSeconds, required completed}) async {
        saved.add(LectureProgressSample(
            positionSeconds: position,
            watchedSeconds: watchedSeconds,
            completed: completed));
      },
      onError: (_, __) {},
    );

    coordinator.record(4);
    coordinator.record(8);
    await coordinator.flushPending();

    expect(saved.map((sample) => sample.positionSeconds), [8]);
    await coordinator.close();
  });

  test('serializes in-flight writes and preserves completion intent', () async {
    final firstWrite = Completer<void>();
    final saved = <LectureProgressSample>[];
    final coordinator = LectureProgressCoordinator(
      minimumInterval: const Duration(hours: 1),
      persist: (position, {required watchedSeconds, required completed}) async {
        saved.add(LectureProgressSample(
            positionSeconds: position,
            watchedSeconds: watchedSeconds,
            completed: completed));
        if (saved.length == 1) await firstWrite.future;
      },
      onError: (_, __) {},
    );

    coordinator.record(10);
    final firstFlush = coordinator.flushPending();
    await Future<void>.delayed(Duration.zero);
    coordinator.record(20, completed: true);
    firstWrite.complete();
    await firstFlush;
    await coordinator.flushPending();

    expect(saved.map((sample) => sample.positionSeconds), [10, 20]);
    expect(saved.last.completed, isTrue);
    await coordinator.close();
  });

  test('failed sync remains pending for explicit retry', () async {
    var fail = true;
    var errors = 0;
    final saved = <int>[];
    final store = _MemoryProgressStore();
    final coordinator = _coordinator(
      store: store,
      accountId: 'candidate-a',
      persist: (position, {required watchedSeconds, required completed}) async {
        if (fail) throw StateError('offline');
        saved.add(position);
      },
      onError: (_, __) => errors++,
    );

    coordinator.record(42);
    await coordinator.flushPending();
    expect(store.samples.values.single.positionSeconds, 42);
    fail = false;
    await coordinator.flushPending();

    expect(errors, 1);
    expect(saved, [42]);
    await coordinator.close();
  });

  test('close flushes the latest sample and rejects future writes', () async {
    final saved = <int>[];
    final coordinator = LectureProgressCoordinator(
      minimumInterval: const Duration(hours: 1),
      persist: (position,
              {required watchedSeconds, required completed}) async =>
          saved.add(position),
      onError: (_, __) {},
    );

    coordinator.record(15);
    await coordinator.close();
    coordinator.record(30, flush: true);

    expect(saved, [15]);
  });

  test('recovers failed progress after restart and clears server ack',
      () async {
    final store = _MemoryProgressStore();
    var shouldFail = true;
    final sent = <LectureProgressSample>[];
    final first = _coordinator(
      store: store,
      accountId: 'candidate-a',
      persist: (position, {required watchedSeconds, required completed}) async {
        if (shouldFail) throw StateError('offline');
        sent.add(LectureProgressSample(
          positionSeconds: position,
          watchedSeconds: watchedSeconds,
          completed: completed,
        ));
      },
    );

    first.record(42, watchedSeconds: 30, completed: true);
    await first.flushPending();
    await first.close();
    expect(store.samples, hasLength(1));

    shouldFail = false;
    final restarted = _coordinator(
      store: store,
      accountId: 'candidate-a',
      persist: (position, {required watchedSeconds, required completed}) async {
        sent.add(LectureProgressSample(
          positionSeconds: position,
          watchedSeconds: watchedSeconds,
          completed: completed,
        ));
      },
    );
    await restarted.restorePending();
    expect(restarted.pendingSample?.positionSeconds, 42);
    await restarted.flushPending();

    expect(sent.single.positionSeconds, 42);
    expect(sent.single.completed, isTrue);
    expect(store.samples, isEmpty);
    await restarted.close();
  });

  test('pending progress is isolated by authenticated account', () async {
    final store = _MemoryProgressStore();
    final first = _coordinator(
      store: store,
      accountId: 'candidate-a',
      persist: (_, {required watchedSeconds, required completed}) async {
        throw StateError('offline');
      },
    );
    first.record(12);
    await first.flushPending();

    final second = _coordinator(
      store: store,
      accountId: 'candidate-b',
      persist: (_, {required watchedSeconds, required completed}) async {},
    );
    await second.restorePending();

    expect(second.pendingSample, isNull);
    expect(store.samples, hasLength(1));
    await first.close();
    await second.close();
  });

  test('newer server progress supersedes a recovered pending sample', () async {
    final store = _MemoryProgressStore();
    final pendingTime = DateTime.utc(2026, 10, 28, 12);
    store.samples['candidate-a/course-a/lecture-a'] = LectureProgressSample(
      positionSeconds: 20,
      watchedSeconds: 18,
      completed: false,
      recordedAt: pendingTime,
    );
    final coordinator = _coordinator(
      store: store,
      accountId: 'candidate-a',
      persist: (_, {required watchedSeconds, required completed}) async {
        fail('A superseded sample must not be sent.');
      },
    );
    await coordinator.restorePending();
    await coordinator.reconcile(
      serverPositionSeconds: 8,
      serverWatchedSeconds: 8,
      serverCompleted: false,
      serverUpdatedAt: pendingTime.add(const Duration(seconds: 1)),
    );

    expect(coordinator.pendingSample, isNull);
    expect(store.samples, isEmpty);
    await coordinator.close();
  });

  test('acknowledging an old write preserves a newer queued sample', () async {
    final store = _MemoryProgressStore();
    final request = Completer<void>();
    var writes = 0;
    final coordinator = _coordinator(
      store: store,
      accountId: 'candidate-a',
      persist: (_, {required watchedSeconds, required completed}) async {
        writes++;
        if (writes == 1) await request.future;
      },
    );

    coordinator.record(10);
    final firstFlush = coordinator.flushPending();
    await Future<void>.delayed(Duration.zero);
    coordinator.record(20);
    request.complete();
    await firstFlush;
    await coordinator.flushPending();

    expect(writes, 2);
    expect(store.samples, isEmpty);
    await coordinator.close();
  });
}
