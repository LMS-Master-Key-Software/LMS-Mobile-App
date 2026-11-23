import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../../../utils/failure.dart';
import '../../domain/repositories/academy_repositories.dart';

/// Server-owned level lifecycle: start the level, then read its progress.
///
/// Rules this cubit exists to enforce:
///
/// * Completion is **never** computed locally. The API does not return the
///   requirement list, so there is nothing to count.
/// * `POST /start` is idempotent, so opening a level may call it every time.
/// * A `null` progress payload means "not started", not an error.
/// * A newer published release never moves an existing pin, so the cubit
///   never asks the candidate to restart.
class LevelProgressCubit extends Cubit<RequestState<LevelProgressDto?>> {
  LevelProgressCubit(this._repository)
      : super(const RequestInitial<LevelProgressDto?>());

  final LearningCatalogRepository _repository;

  String? _levelId;
  bool _startInFlight = false;

  /// The level this cubit last acted on.
  String? get levelId => _levelId;

  /// Progress currently held, or `null` while loading or not started.
  LevelProgressDto? get progress => switch (state) {
        RequestSuccess(:final data) => data,
        _ => null,
      };

  /// True only when the server says so.
  bool get isCompleted => progress?.isCompleted ?? false;

  /// Called when the candidate opens a level.
  ///
  /// Safe to call repeatedly: the endpoint is idempotent and concurrent calls
  /// are collapsed. If the candidate instead goes straight to an assessment,
  /// starting the attempt pins the release server-side anyway.
  Future<void> start(String levelId) async {
    if (_startInFlight && _levelId == levelId) return;
    _levelId = levelId;
    _startInFlight = true;
    emit(const RequestLoading<LevelProgressDto?>());

    final result = await _repository.startLevel(levelId);
    _startInFlight = false;
    if (isClosed) return;
    emit(result.fold(
      RequestFailure<LevelProgressDto?>.new,
      RequestSuccess<LevelProgressDto?>.new,
    ));
  }

  /// Re-reads the pin. Call this after an attempt is submitted with
  /// `is_passed: true` to learn whether the level is now complete.
  Future<LevelProgressDto?> refresh(String levelId) async {
    _levelId = levelId;
    if (!state.isSuccess) emit(const RequestLoading<LevelProgressDto?>());

    final result = await _repository.levelProgress(levelId);
    if (isClosed) return null;
    return result.fold(
      (failure) {
        emit(RequestFailure<LevelProgressDto?>(failure));
        return null;
      },
      (progress) {
        emit(RequestSuccess<LevelProgressDto?>(progress));
        return progress;
      },
    );
  }

  /// The failure held by the current state, if any.
  Failure? get failure => switch (state) {
        RequestFailure(:final failure) => failure,
        _ => null,
      };
}
