import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../utils/async_state.dart';
import '../../domain/entities/assessment_result.dart';
import '../../domain/usecases/assessment_usecases.dart';

class AssessmentResultCubit extends Cubit<RequestState<AssessmentResult>> {
  AssessmentResultCubit({required GetAssessmentResult getResult})
      : _getResult = getResult,
        super(const RequestInitial<AssessmentResult>());

  final GetAssessmentResult _getResult;

  Future<void> load(String attemptId) async {
    emit(const RequestLoading());
    final result = await _getResult(attemptId);
    if (isClosed) return;
    emit(result.fold(RequestFailure.new, RequestSuccess.new));
  }
}
