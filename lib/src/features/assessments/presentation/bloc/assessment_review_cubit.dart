import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../utils/async_state.dart';
import '../../domain/entities/assessment_review.dart';
import '../../domain/usecases/assessment_usecases.dart';

class AssessmentReviewCubit extends Cubit<RequestState<AssessmentReview>> {
  AssessmentReviewCubit({required GetAssessmentReview getReview})
      : _getReview = getReview,
        super(const RequestInitial<AssessmentReview>());

  final GetAssessmentReview _getReview;

  Future<void> load(String attemptId) async {
    emit(const RequestLoading());
    final result = await _getReview(attemptId);
    if (isClosed) return;
    emit(result.fold(RequestFailure.new, RequestSuccess.new));
  }
}
