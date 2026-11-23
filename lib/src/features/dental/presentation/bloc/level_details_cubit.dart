import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../domain/repositories/academy_repositories.dart';

/// `GET /v1/levels/{level}` — one level with its modules.
///
/// Holds only what the server returned. Progress and completion live in
/// [LevelProgressCubit]; this cubit never derives either.
class LevelDetailsCubit extends Cubit<RequestState<LevelDto>> {
  LevelDetailsCubit(this._repository) : super(const RequestInitial<LevelDto>());

  final LearningCatalogRepository _repository;

  Future<void> load(String levelId) async {
    emit(const RequestLoading<LevelDto>());
    final result = await _repository.level(levelId);
    if (isClosed) return;
    emit(result.fold(
        RequestFailure<LevelDto>.new, RequestSuccess<LevelDto>.new));
  }
}
