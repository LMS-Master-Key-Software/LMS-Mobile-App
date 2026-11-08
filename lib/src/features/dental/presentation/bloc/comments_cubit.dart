import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../../../utils/failure.dart';
import '../../domain/repositories/academy_repositories.dart';

class CommentsState {
  const CommentsState({
    this.comments = const RequestInitial<List<CommentDto>>(),
    this.posting = false,
    this.postFailure,
  });

  final RequestState<List<CommentDto>> comments;
  final bool posting;
  final Failure? postFailure;

  CommentsState copyWith({
    RequestState<List<CommentDto>>? comments,
    bool? posting,
    Failure? postFailure,
    bool clearPostFailure = false,
  }) =>
      CommentsState(
        comments: comments ?? this.comments,
        posting: posting ?? this.posting,
        postFailure: clearPostFailure ? null : postFailure ?? this.postFailure,
      );
}

/// Comments on a lecture, module or course. [scope] is the contract segment
/// (`lectures`, `modules` or `courses`).
class CommentsCubit extends Cubit<CommentsState> {
  CommentsCubit(this._repository) : super(const CommentsState());

  final CommentsRepository _repository;

  Future<void> load(String scope, String id) async {
    emit(state.copyWith(
        comments: const RequestLoading(), clearPostFailure: true));
    final result = await _repository.comments(scope, id);
    if (isClosed) return;
    emit(state.copyWith(
      comments: result.fold(
        RequestFailure<List<CommentDto>>.new,
        (page) => RequestSuccess(page.items),
      ),
    ));
  }

  Future<bool> add(String scope, String id, String body) async {
    emit(state.copyWith(posting: true, clearPostFailure: true));
    final result = await _repository.addComment(scope, id, body);
    if (isClosed) return false;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(posting: false, postFailure: failure));
      return false;
    }
    emit(state.copyWith(posting: false));
    await load(scope, id);
    return true;
  }

  Future<bool> reply(
      String scope, String id, String commentId, String body) async {
    emit(state.copyWith(posting: true, clearPostFailure: true));
    final result = await _repository.reply(scope, id, commentId, body);
    if (isClosed) return false;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(posting: false, postFailure: failure));
      return false;
    }
    emit(state.copyWith(posting: false));
    await load(scope, id);
    return true;
  }
}
