import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../../../utils/failure.dart';
import '../../domain/repositories/academy_repositories.dart';

/// One lecture plus the state of any resource download in flight.
class LectureDetailsState {
  const LectureDetailsState({
    this.lecture = const RequestInitial<LectureSummaryDto>(),
    this.openingResourceId,
    this.resourceFailure,
  });

  final RequestState<LectureSummaryDto> lecture;

  /// The resource whose signed URL is being fetched, so only its own row
  /// shows a spinner.
  final String? openingResourceId;

  /// Why the last download could not start. Shown, never swallowed.
  final Failure? resourceFailure;

  LectureDetailsState copyWith({
    RequestState<LectureSummaryDto>? lecture,
    String? openingResourceId,
    bool clearOpening = false,
    Failure? resourceFailure,
    bool clearResourceFailure = false,
  }) =>
      LectureDetailsState(
        lecture: lecture ?? this.lecture,
        openingResourceId:
            clearOpening ? null : openingResourceId ?? this.openingResourceId,
        resourceFailure: clearResourceFailure
            ? null
            : resourceFailure ?? this.resourceFailure,
      );
}

/// `GET /v1/lectures/{lecture}` plus `GET /v1/resources/{resource}/download`.
///
/// The delivered lecture endpoint is keyed by the lecture alone. The module id
/// in the route is kept only so the player and attachment screens keep their
/// own paths working.
class LectureDetailsCubit extends Cubit<LectureDetailsState> {
  LectureDetailsCubit(this._repository) : super(const LectureDetailsState());

  final LearningCatalogRepository _repository;

  Future<void> load(String lectureId) async {
    emit(state.copyWith(
      lecture: const RequestLoading<LectureSummaryDto>(),
      clearResourceFailure: true,
    ));
    final result = await _repository.lecture(lectureId);
    if (isClosed) return;
    emit(state.copyWith(
      lecture: result.fold(RequestFailure<LectureSummaryDto>.new,
          RequestSuccess<LectureSummaryDto>.new),
    ));
  }

  /// Exchanges a resource id for its short-lived signed URL.
  ///
  /// Returns `null` when the server refused; the failure is left on the state
  /// so the screen can say why instead of opening nothing.
  Future<Uri?> openResource(String resourceId) async {
    if (state.openingResourceId != null) return null;
    emit(state.copyWith(
      openingResourceId: resourceId,
      clearResourceFailure: true,
    ));
    final result = await _repository.resourceDownload(resourceId);
    if (isClosed) return null;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(clearOpening: true, resourceFailure: failure));
      return null;
    }
    emit(state.copyWith(clearOpening: true));
    return result.getRight().toNullable()?.url;
  }
}
