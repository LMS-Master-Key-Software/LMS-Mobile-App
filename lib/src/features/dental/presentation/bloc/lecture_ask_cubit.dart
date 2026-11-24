import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../../../utils/failure.dart';
import '../../domain/repositories/academy_repositories.dart';

/// One lecture's asks — `GET /v1/lectures/{lecture}/asks` — plus the state of
/// the composer underneath them.
///
/// The endpoint pages 20 at a time, newest first, so the loaded asks are kept
/// as one growing list and [loadMore] appends the next page to it.
class LectureAskState {
  const LectureAskState({
    this.asks = const RequestInitial<List<LectureQuestionDto>>(),
    this.currentPage = 0,
    this.lastPage = 1,
    this.total = 0,
    this.loadingMore = false,
    this.loadMoreFailure,
    this.submitting = false,
    this.submitFailure,
  });

  final RequestState<List<LectureQuestionDto>> asks;

  /// Highest page loaded so far. `0` until the first page arrives.
  final int currentPage;
  final int lastPage;

  /// `meta.total_Items` — every ask on the lecture, not just the loaded ones.
  final int total;

  final bool loadingMore;

  /// Set when the last [loadMore] failed. The already-loaded asks stay on
  /// screen; only the "load more" action reports the reason.
  final Failure? loadMoreFailure;

  final bool submitting;

  /// Set when the last submit was rejected. Held so the screen can show the
  /// reason instead of pretending the ask was sent.
  final Failure? submitFailure;

  /// Whether the server has another page after the ones loaded.
  bool get hasMore => currentPage > 0 && currentPage < lastPage;

  LectureAskState copyWith({
    RequestState<List<LectureQuestionDto>>? asks,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? loadingMore,
    Failure? loadMoreFailure,
    bool clearLoadMoreFailure = false,
    bool? submitting,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
  }) =>
      LectureAskState(
        asks: asks ?? this.asks,
        currentPage: currentPage ?? this.currentPage,
        lastPage: lastPage ?? this.lastPage,
        total: total ?? this.total,
        loadingMore: loadingMore ?? this.loadingMore,
        loadMoreFailure: clearLoadMoreFailure
            ? null
            : loadMoreFailure ?? this.loadMoreFailure,
        submitting: submitting ?? this.submitting,
        submitFailure:
            clearSubmitFailure ? null : submitFailure ?? this.submitFailure,
      );
}

class LectureAskCubit extends Cubit<LectureAskState> {
  LectureAskCubit(this._repository) : super(const LectureAskState());

  final LectureAskRepository _repository;

  /// Reads the first page, replacing whatever was loaded before.
  Future<void> load(String lectureId) async {
    emit(state.copyWith(
      asks: const RequestLoading<List<LectureQuestionDto>>(),
      clearSubmitFailure: true,
      clearLoadMoreFailure: true,
      loadingMore: false,
    ));
    final result = await _repository.asks(lectureId);
    if (isClosed) return;
    emit(result.fold(
      (failure) => state.copyWith(
        asks: RequestFailure<List<LectureQuestionDto>>(failure),
        currentPage: 0,
      ),
      (page) => state.copyWith(
        asks: RequestSuccess<List<LectureQuestionDto>>(page.items),
        currentPage: page.currentPage,
        lastPage: page.lastPage,
        total: page.total,
      ),
    ));
  }

  /// Appends the page after the last one loaded. A no-op while a page is in
  /// flight or when the server reports none left.
  Future<void> loadMore(String lectureId) async {
    final loaded = state.asks;
    if (state.loadingMore ||
        !state.hasMore ||
        loaded is! RequestSuccess<List<LectureQuestionDto>>) {
      return;
    }
    emit(state.copyWith(loadingMore: true, clearLoadMoreFailure: true));
    final next = state.currentPage + 1;
    final result = await _repository.asks(lectureId, page: next);
    if (isClosed) return;
    emit(result.fold(
      (failure) => state.copyWith(loadingMore: false, loadMoreFailure: failure),
      (page) => state.copyWith(
        asks: RequestSuccess<List<LectureQuestionDto>>(
          [...loaded.data, ...page.items],
        ),
        currentPage: page.currentPage,
        lastPage: page.lastPage,
        total: page.total,
        loadingMore: false,
      ),
    ));
  }

  /// Posts an ask. Returns true only when the server accepted it.
  ///
  /// The created ask comes back in the `201` body, so it is put at the top of
  /// the loaded list — the order the endpoint itself would return it in — and
  /// no extra read is spent against the 10-per-minute limit.
  Future<bool> submit(String lectureId, String body) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return false;
    emit(state.copyWith(submitting: true, clearSubmitFailure: true));
    final result = await _repository.submitAsk(lectureId, trimmed);
    if (isClosed) return false;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(submitting: false, submitFailure: failure));
      return false;
    }
    final created = result.getRight().toNullable()!;
    final loaded = state.asks;
    emit(state.copyWith(
      submitting: false,
      total: state.total + 1,
      asks: loaded is RequestSuccess<List<LectureQuestionDto>>
          ? RequestSuccess<List<LectureQuestionDto>>([created, ...loaded.data])
          : RequestSuccess<List<LectureQuestionDto>>([created]),
      currentPage: state.currentPage < 1 ? 1 : state.currentPage,
    ));
    return true;
  }
}
