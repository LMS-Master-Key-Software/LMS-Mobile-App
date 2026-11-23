import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../../../utils/failure.dart';
import '../../domain/repositories/academy_repositories.dart';

/// Questions and instructor replies for one lecture, plus the submit state.
class LectureAskState {
  const LectureAskState({
    this.questions = const RequestInitial<List<LectureQuestionDto>>(),
    this.submitting = false,
    this.submitFailure,
  });

  final RequestState<List<LectureQuestionDto>> questions;
  final bool submitting;

  /// Set when the last submit was rejected. Held so the screen can show the
  /// reason instead of pretending the question was sent.
  final Failure? submitFailure;

  LectureAskState copyWith({
    RequestState<List<LectureQuestionDto>>? questions,
    bool? submitting,
    Failure? submitFailure,
    bool clearSubmitFailure = false,
  }) =>
      LectureAskState(
        questions: questions ?? this.questions,
        submitting: submitting ?? this.submitting,
        submitFailure:
            clearSubmitFailure ? null : submitFailure ?? this.submitFailure,
      );
}

class LectureAskCubit extends Cubit<LectureAskState> {
  LectureAskCubit(this._repository) : super(const LectureAskState());

  final LectureAskRepository _repository;

  Future<void> load(String lectureId) async {
    emit(state.copyWith(
        questions: const RequestLoading<List<LectureQuestionDto>>(),
        clearSubmitFailure: true));
    final result = await _repository.questions(lectureId);
    if (isClosed) return;
    emit(state.copyWith(
      questions: result.fold(RequestFailure<List<LectureQuestionDto>>.new,
          RequestSuccess<List<LectureQuestionDto>>.new),
    ));
  }

  /// Returns true only when the server accepted the question.
  Future<bool> submit(String lectureId, String body) async {
    if (body.trim().isEmpty) return false;
    emit(state.copyWith(submitting: true, clearSubmitFailure: true));
    final result = await _repository.submitQuestion(lectureId, body.trim());
    if (isClosed) return false;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(submitting: false, submitFailure: failure));
      return false;
    }
    emit(state.copyWith(submitting: false));
    await load(lectureId);
    return true;
  }
}
