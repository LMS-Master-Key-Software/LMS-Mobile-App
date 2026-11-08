import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../domain/repositories/academy_repositories.dart';

class AssessmentState {
  const AssessmentState({
    this.eligibility = const RequestInitial<AssessmentEligibilityDto>(),
    this.questions = const RequestInitial<List<AssessmentQuestionDto>>(),
    this.result = const RequestInitial<AssessmentResultDto>(),
    this.answers = const {},
    this.submitting = false,
  });

  final RequestState<AssessmentEligibilityDto> eligibility;
  final RequestState<List<AssessmentQuestionDto>> questions;
  final RequestState<AssessmentResultDto> result;

  /// question id → chosen option id.
  final Map<String, String> answers;
  final bool submitting;

  bool get canSubmit => switch (questions) {
        RequestSuccess(:final data) =>
          data.isNotEmpty && data.every((q) => answers.containsKey(q.id)),
        _ => false,
      };

  AssessmentState copyWith({
    RequestState<AssessmentEligibilityDto>? eligibility,
    RequestState<List<AssessmentQuestionDto>>? questions,
    RequestState<AssessmentResultDto>? result,
    Map<String, String>? answers,
    bool? submitting,
  }) =>
      AssessmentState(
        eligibility: eligibility ?? this.eligibility,
        questions: questions ?? this.questions,
        result: result ?? this.result,
        answers: answers ?? this.answers,
        submitting: submitting ?? this.submitting,
      );
}

/// Drives a lecture quiz, a module exam or a level final exam — the scope is
/// the only difference.
class AssessmentCubit extends Cubit<AssessmentState> {
  AssessmentCubit(this._repository) : super(const AssessmentState());

  final AssessmentsRepository _repository;

  Future<void> loadEligibility(AssessmentScope scope, String id) async {
    emit(state.copyWith(eligibility: const RequestLoading()));
    final result = await _repository.eligibility(scope, id);
    if (isClosed) return;
    emit(state.copyWith(
      eligibility: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  Future<void> start(AssessmentScope scope, String id) async {
    emit(state.copyWith(
      questions: const RequestLoading(),
      result: const RequestInitial<AssessmentResultDto>(),
      answers: const {},
    ));
    final result = await _repository.questions(scope, id);
    if (isClosed) return;
    emit(state.copyWith(
      questions: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  void answer(String questionId, String optionId) {
    emit(state.copyWith(answers: {...state.answers, questionId: optionId}));
  }

  Future<void> submit(AssessmentScope scope, String id) async {
    if (!state.canSubmit || state.submitting) return;
    emit(state.copyWith(submitting: true));
    final result = await _repository.submit(scope, id, state.answers);
    if (isClosed) return;
    emit(state.copyWith(
      submitting: false,
      result: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
    if (result.isRight()) await loadEligibility(scope, id);
  }

  void reset() => emit(const AssessmentState());
}
