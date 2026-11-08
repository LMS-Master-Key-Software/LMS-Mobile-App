import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../domain/repositories/academy_repositories.dart';

/// Levels → modules → lectures. The locked state is server-owned; the client
/// never computes it.
class MyLearningCubit extends Cubit<RequestState<List<LevelDto>>> {
  MyLearningCubit(this._repository)
      : super(const RequestInitial<List<LevelDto>>());

  final LearningCatalogRepository _repository;

  Future<void> load() async {
    emit(const RequestLoading());
    final result = await _repository.myLearning();
    if (isClosed) return;
    emit(result.fold(RequestFailure.new, RequestSuccess.new));
  }

  LevelDto? levelOf(String moduleId) => switch (state) {
        RequestSuccess(:final data) => data
            .where(
                (level) => level.modules.any((module) => module.id == moduleId))
            .firstOrNull,
        _ => null,
      };

  ModuleDto? module(String moduleId) => switch (state) {
        RequestSuccess(:final data) => data
            .expand((level) => level.modules)
            .where((module) => module.id == moduleId)
            .firstOrNull,
        _ => null,
      };
}
