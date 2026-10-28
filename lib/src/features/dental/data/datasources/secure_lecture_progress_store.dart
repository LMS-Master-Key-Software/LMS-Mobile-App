import 'dart:convert';

import 'package:cources/src/features/dental/domain/lecture_progress_coordinator.dart';
import 'package:cources/src/services/secure_storage_service.dart';

/// Stores the latest unacknowledged progress sample in platform secure storage.
class SecureLectureProgressStore implements LectureProgressPendingStore {
  const SecureLectureProgressStore();

  String _key(String accountId, String courseId, String lectureId) {
    String encode(String value) => base64Url.encode(utf8.encode(value));
    return 'lecture_progress_v1_${encode(accountId)}_${encode(courseId)}_${encode(lectureId)}';
  }

  Future<String?> _read(String key) async {
    final result = await SecureStorageService.instance.read(key);
    return result.fold((failure) => throw failure, (value) => value);
  }

  Future<void> _write(String key, String value) async {
    final result = await SecureStorageService.instance.write(key, value);
    result.fold((failure) => throw failure, (_) {});
  }

  Future<void> _delete(String key) async {
    final result = await SecureStorageService.instance.delete(key);
    result.fold((failure) => throw failure, (_) {});
  }

  String _encode(LectureProgressSample sample) => jsonEncode({
        'position_seconds': sample.positionSeconds,
        'watched_seconds': sample.watchedSeconds,
        'completed': sample.completed,
        'recorded_at': sample.recordedAt?.toUtc().toIso8601String(),
      });

  LectureProgressSample? _decode(String? value) {
    if (value == null) return null;
    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid saved lecture progress.');
    }
    final position = decoded['position_seconds'];
    final watched = decoded['watched_seconds'];
    final completed = decoded['completed'];
    final rawRecordedAt = decoded['recorded_at'];
    final recordedAt = rawRecordedAt == null
        ? null
        : DateTime.tryParse(rawRecordedAt is String ? rawRecordedAt : '');
    if (position is! int ||
        position < 0 ||
        watched is! int ||
        watched < 0 ||
        completed is! bool ||
        (rawRecordedAt != null && recordedAt == null)) {
      throw const FormatException('Invalid saved lecture progress.');
    }
    return LectureProgressSample(
      positionSeconds: position,
      watchedSeconds: watched,
      completed: completed,
      recordedAt: recordedAt,
    );
  }

  @override
  Future<LectureProgressSample?> read({
    required String accountId,
    required String courseId,
    required String lectureId,
  }) async =>
      _decode(await _read(_key(accountId, courseId, lectureId)));

  @override
  Future<void> write({
    required String accountId,
    required String courseId,
    required String lectureId,
    required LectureProgressSample sample,
  }) =>
      _write(_key(accountId, courseId, lectureId), _encode(sample));

  @override
  Future<void> deleteIfMatches({
    required String accountId,
    required String courseId,
    required String lectureId,
    required LectureProgressSample sample,
  }) async {
    final key = _key(accountId, courseId, lectureId);
    final current = await _read(key);
    if (current != null && _encode(_decode(current)!) == _encode(sample)) {
      await _delete(key);
    }
  }
}
