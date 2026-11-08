import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/academy_dto.dart';
import '../../../../utils/async_state.dart';
import '../../../../utils/failure.dart';
import '../../domain/repositories/academy_repositories.dart';

class DeviceSessionState {
  const DeviceSessionState({
    this.session = const RequestInitial<DeviceSessionDto>(),
    this.submitting = false,
    this.requestFailure,
  });

  final RequestState<DeviceSessionDto> session;
  final bool submitting;
  final Failure? requestFailure;

  /// True when the server reported this account active on another device.
  bool get conflicted => switch (session) {
        RequestFailure(:final failure) => failure is ForbiddenFailure,
        RequestSuccess(:final data) => !data.boundToThisDevice,
        _ => false,
      };

  DeviceSessionState copyWith({
    RequestState<DeviceSessionDto>? session,
    bool? submitting,
    Failure? requestFailure,
    bool clearRequestFailure = false,
  }) =>
      DeviceSessionState(
        session: session ?? this.session,
        submitting: submitting ?? this.submitting,
        requestFailure:
            clearRequestFailure ? null : requestFailure ?? this.requestFailure,
      );
}

/// Single-device enforcement plus the administrator-approved change request.
class DeviceSessionCubit extends Cubit<DeviceSessionState> {
  DeviceSessionCubit(this._repository) : super(const DeviceSessionState());

  final DeviceRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(
        session: const RequestLoading(), clearRequestFailure: true));
    final result = await _repository.session();
    if (isClosed) return;
    emit(state.copyWith(
      session: result.fold(RequestFailure.new, RequestSuccess.new),
    ));
  }

  Future<bool> requestChange(String reason) async {
    emit(state.copyWith(submitting: true, clearRequestFailure: true));
    final result = await _repository.requestChange(reason);
    if (isClosed) return false;
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(state.copyWith(submitting: false, requestFailure: failure));
      return false;
    }
    emit(state.copyWith(submitting: false));
    await load();
    return true;
  }
}
