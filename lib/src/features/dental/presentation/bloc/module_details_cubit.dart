import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../domain/repositories/academy_repositories.dart';

/// `GET /v1/modules/{module}` — one module with its lectures.
///
/// The module payload carries its own lecture list, lock state and lock
/// reason, so the screen needs exactly one call. Nothing here is derived:
/// `locked`, `completed` and the exam link are all server-owned.
class ModuleDetailsCubit extends Cubit<RequestState<ModuleDto>> {
  ModuleDetailsCubit(this._repository)
      : super(const RequestInitial<ModuleDto>());

  final LearningCatalogRepository _repository;

  Future<void> load(String moduleId) async {
    emit(const RequestLoading<ModuleDto>());
    final result = await _repository.module(moduleId);
    if (isClosed) return;
    emit(result.fold(
        RequestFailure<ModuleDto>.new, RequestSuccess<ModuleDto>.new));
  }
}
