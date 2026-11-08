import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../services/api/api_dto.dart';
import '../../../../utils/async_state.dart';
import '../../domain/repositories/academy_repositories.dart';

class NotificationsState {
  const NotificationsState({
    this.items = const RequestInitial<List<ApiNotificationDto>>(),
    this.unreadCount = 0,
  });

  final RequestState<List<ApiNotificationDto>> items;
  final int unreadCount;

  NotificationsState copyWith({
    RequestState<List<ApiNotificationDto>>? items,
    int? unreadCount,
  }) =>
      NotificationsState(
        items: items ?? this.items,
        unreadCount: unreadCount ?? this.unreadCount,
      );
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository) : super(const NotificationsState());

  final NotificationsRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(items: const RequestLoading()));
    final result = await _repository.list();
    if (isClosed) return;
    emit(state.copyWith(
      items: result.fold(
        RequestFailure<List<ApiNotificationDto>>.new,
        (page) => RequestSuccess(page.items),
      ),
    ));
    await refreshUnreadCount();
  }

  Future<void> refreshUnreadCount() async {
    final result = await _repository.unreadCount();
    if (isClosed) return;
    result.fold(
      (_) {},
      (count) => emit(state.copyWith(unreadCount: count)),
    );
  }

  Future<void> markRead(String id) async {
    final result = await _repository.markRead(id);
    if (isClosed || result.isLeft()) return;
    await load();
  }

  Future<void> markAllRead() async {
    final result = await _repository.markAllRead();
    if (isClosed || result.isLeft()) return;
    await load();
  }
}
