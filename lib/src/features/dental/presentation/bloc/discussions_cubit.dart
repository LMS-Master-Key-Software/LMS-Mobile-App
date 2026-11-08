import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../../../utils/failure.dart';
import '../../domain/repositories/academy_repositories.dart';

class DiscussionsState {
  const DiscussionsState({
    this.threads = const RequestInitial<List<DiscussionThreadDto>>(),
    this.detail = const RequestInitial<DiscussionThreadDto>(),
    this.posting = false,
    this.postFailure,
  });

  final RequestState<List<DiscussionThreadDto>> threads;
  final RequestState<DiscussionThreadDto> detail;
  final bool posting;
  final Failure? postFailure;

  DiscussionsState copyWith({
    RequestState<List<DiscussionThreadDto>>? threads,
    RequestState<DiscussionThreadDto>? detail,
    bool? posting,
    Failure? postFailure,
    bool clearPostFailure = false,
  }) =>
      DiscussionsState(
        threads: threads ?? this.threads,
        detail: detail ?? this.detail,
        posting: posting ?? this.posting,
        postFailure: clearPostFailure ? null : postFailure ?? this.postFailure,
      );
}

/// Module discussions — separate from lecture comments.
class DiscussionsCubit extends Cubit<DiscussionsState> {
  DiscussionsCubit(this._repository) : super(const DiscussionsState());

  final DiscussionsRepository _repository;

  Future<void> load(String moduleId) async {
    emit(state.copyWith(
        threads: const RequestLoading(), clearPostFailure: true));
    final result = await _repository.threads(moduleId);
    if (isClosed) return;
    emit(state.copyWith(
      threads: result.fold(
        RequestFailure<List<DiscussionThreadDto>>.new,
        (page) => RequestSuccess(page.items),
      ),
    ));
  }

  Future<void> openThread(String moduleId, String id) async {
    emit(state.copyWith(detail: const RequestLoading()));
    final result = await _repository.thread(moduleId, id);
    if (isClosed) return;
    emit(state.copyWith(
      detail: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  Future<bool> start(String moduleId, String title, String body) async {
    emit(state.copyWith(posting: true, clearPostFailure: true));
    final result = await _repository.start(moduleId, title: title, body: body);
    if (isClosed) return false;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(posting: false, postFailure: failure));
      return false;
    }
    emit(state.copyWith(posting: false));
    await load(moduleId);
    return true;
  }

  Future<bool> reply(String moduleId, String id, String body) async {
    emit(state.copyWith(posting: true, clearPostFailure: true));
    final result = await _repository.reply(moduleId, id, body);
    if (isClosed) return false;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(posting: false, postFailure: failure));
      return false;
    }
    emit(state.copyWith(posting: false));
    await openThread(moduleId, id);
    return true;
  }
}
