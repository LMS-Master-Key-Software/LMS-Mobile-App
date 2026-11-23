import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../domain/repositories/academy_repositories.dart';

/// Read-only academy announcements.
///
/// An empty success is the expected state until the endpoint is delivered;
/// the screen renders "no announcements yet", never an error.
class AnnouncementsCubit extends Cubit<RequestState<List<AnnouncementDto>>> {
  AnnouncementsCubit(this._repository)
      : super(const RequestInitial<List<AnnouncementDto>>());

  final AnnouncementsRepository _repository;

  Future<void> load() async {
    emit(const RequestLoading<List<AnnouncementDto>>());
    final result = await _repository.announcements();
    if (isClosed) return;
    emit(result.fold(RequestFailure<List<AnnouncementDto>>.new,
        RequestSuccess<List<AnnouncementDto>>.new));
  }
}
