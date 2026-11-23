import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../utils/async_state.dart';
import '../../domain/entities/assessment.dart';
import '../../domain/entities/assessment_attempt.dart';
import '../../domain/usecases/assessment_usecases.dart';
import 'assessment_run_state.dart';

class AssessmentRunCubit extends Cubit<AssessmentRunState> {
  AssessmentRunCubit({
    required String assessmentId,
    required GetAssessment getAssessment,
    required StartAssessmentAttempt startAttempt,
    required GetAssessmentAttempt getAttempt,
    required SaveAssessmentAnswer saveAnswer,
    required SubmitAssessmentAttempt submitAttempt,
    required DateTime Function() now,
  })  : _assessmentId = assessmentId,
        _getAssessment = getAssessment,
        _startAttempt = startAttempt,
        _getAttempt = getAttempt,
        _saveAnswer = saveAnswer,
        _submitAttempt = submitAttempt,
        _now = now,
        super(const AssessmentRunState());

  final String _assessmentId;
  final GetAssessment _getAssessment;
  final StartAssessmentAttempt _startAttempt;
  final GetAssessmentAttempt _getAttempt;
  final SaveAssessmentAnswer _saveAnswer;
  final SubmitAssessmentAttempt _submitAttempt;
  final DateTime Function() _now;

  final Map<int, int> _answerVersions = {};
  bool _autoSubmitTriggered = false;

  Future<void> load() async {
    emit(state.copyWith(
      assessment: const RequestLoading(),
      clearActionFailure: true,
    ));
    final result = await _getAssessment(_assessmentId);
    if (isClosed) return;
    emit(state.copyWith(
      assessment: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  String get assessmentId => _assessmentId;

  Future<bool> start() async {
    if (state.starting || state.submitting) return false;
    final assessment = state.assessmentData;
    if (assessment != null && assessment.canStart != true) return false;
    emit(state.copyWith(starting: true, clearActionFailure: true));
    final result = await _startAttempt(_assessmentId);
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(state.copyWith(starting: false, actionFailure: failure));
        return false;
      },
      (attempt) {
        _autoSubmitTriggered = false;
        _answerVersions.clear();
        final expired = attempt.isExpiredAt(_now());
        emit(state.copyWith(
          starting: false,
          attempt: RequestSuccess(attempt),
          answers: attempt.answers,
          expired: expired,
          submittedAttemptId: attempt.isSubmitted ? attempt.id : null,
        ));
        if (expired && !attempt.isSubmitted) {
          _autoSubmitTriggered = true;
          unawaited(submit(automatic: true));
        }
        return true;
      },
    );
  }

  /// Re-reads the attempt from `GET /v1/attempts/{attempt}`.
  ///
  /// The server owns the attempt: it knows whether the window closed while
  /// the app was in the background, and whether the attempt was already
  /// submitted. Re-POSTing the attempts collection would be a write used as
  /// a read, so the dedicated read is used instead.
  Future<void> refreshAttempt() async {
    final attempt = state.attemptData;
    if (attempt == null) return;
    final result = await _getAttempt(attempt.id);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(actionFailure: failure)),
      (updated) {
        emit(state.copyWith(
          attempt: RequestSuccess(updated),
          // The server's selections win per question; a local pick whose
          // save is still in flight is not thrown away.
          answers: {...state.answers, ...updated.answers},
          expired: updated.isExpiredAt(_now()),
          submittedAttemptId: updated.isSubmitted ? updated.id : null,
        ));
      },
    );
  }

  void selectOption({
    required AssessmentQuestion question,
    required int optionId,
  }) {
    final attempt = state.attemptData;
    if (attempt == null || state.submitting || state.expired) return;
    if (state.answers[question.questionId] == optionId) return;
    final previous = state.answers[question.questionId];
    final version = (_answerVersions[question.questionId] ?? 0) + 1;
    _answerVersions[question.questionId] = version;
    emit(state.copyWith(
      answers: {...state.answers, question.questionId: optionId},
      savingQuestionIds: {...state.savingQuestionIds, question.questionId},
      clearActionFailure: true,
    ));
    unawaited(_persistAnswer(
      attempt: attempt,
      question: question,
      optionId: optionId,
      previous: previous,
      version: version,
    ));
  }

  Future<void> _persistAnswer({
    required AssessmentAttempt attempt,
    required AssessmentQuestion question,
    required int optionId,
    required int? previous,
    required int version,
  }) async {
    final result = await _saveAnswer(
      attemptId: attempt.id,
      questionId: question.questionId,
      optionId: optionId,
    );
    if (isClosed) return;
    if (_answerVersions[question.questionId] != version) {
      _removeSaving(question.questionId);
      return;
    }
    _removeSaving(question.questionId);
    result.fold(
      (failure) {
        final answers = Map<int, int>.of(state.answers);
        if (previous == null) {
          answers.remove(question.questionId);
        } else {
          answers[question.questionId] = previous;
        }
        emit(state.copyWith(
          answers: answers,
          actionFailure: failure,
        ));
      },
      (_) {},
    );
  }

  void _removeSaving(int questionId) {
    if (isClosed) return;
    final saving = Set<int>.of(state.savingQuestionIds)..remove(questionId);
    emit(state.copyWith(savingQuestionIds: saving));
  }

  /// Called by the screen countdown and on app resume. The server deadline is
  /// authoritative; the client only triggers submission promptly.
  Future<bool> checkExpiry() async {
    final attempt = state.attemptData;
    if (attempt == null ||
        attempt.isSubmitted ||
        state.submitting ||
        state.expired) {
      return false;
    }
    // Called when the app returns to the foreground. The countdown is only a
    // UX aid, so ask the server what actually happened to the attempt before
    // acting on the local clock.
    await refreshAttempt();
    if (isClosed) return false;
    final current = state.attemptData;
    if (current == null || current.isSubmitted || state.submitting) {
      return false;
    }
    if (!current.isExpiredAt(_now())) return false;
    emit(state.copyWith(expired: true));
    if (_autoSubmitTriggered) return false;
    _autoSubmitTriggered = true;
    return submit(automatic: true);
  }

  Future<bool> submit({bool automatic = false}) async {
    final attempt = state.attemptData;
    if (attempt == null || state.submitting) return false;
    emit(state.copyWith(
      submitting: true,
      clearActionFailure: true,
    ));
    final result = await _submitAttempt(attempt.id);
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(state.copyWith(
          submitting: false,
          actionFailure: failure,
        ));
        return false;
      },
      (_) {
        emit(state.copyWith(
          submitting: false,
          attempt: RequestSuccess(
            attempt.copyWith(status: AssessmentAttemptStatus.submitted),
          ),
          submittedAttemptId: attempt.id,
        ));
        return true;
      },
    );
  }
}
