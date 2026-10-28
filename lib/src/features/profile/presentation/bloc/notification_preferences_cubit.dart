import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cources/src/utils/utils.dart';
import '../../../../services/api/api_runtime.dart';
import '../../../../services/api/candidate_api_gateway.dart';

/// Local in-app preferences. Remote push delivery is not configured yet.
class NotificationPreferencesCubit extends Cubit<Map<String, bool>> {
  NotificationPreferencesCubit(
      {Future<SharedPreferences> Function()? load,
      CandidateApiGateway? gateway,
      ApiRuntimeMode? mode})
      : _load = load ?? SharedPreferences.getInstance,
        _gateway = gateway,
        _mode = mode ?? ApiRuntimeMode.mock,
        super(const {
          'verification': true,
          'lectures': true,
          'quizzes': true,
          'discussions': true,
          'announcements': true,
        }) {
    if (_mode == ApiRuntimeMode.mock) restore();
  }

  static const storagePrefix = 'notification.preference.v1.';
  final Future<SharedPreferences> Function() _load;
  final CandidateApiGateway? _gateway;
  final ApiRuntimeMode _mode;
  RequestState<Map<String, bool>> remoteRequest =
      const RequestInitial<Map<String, bool>>();
  int _generation = 0;

  bool get canEdit =>
      _mode == ApiRuntimeMode.mock ||
      remoteRequest is RequestSuccess<Map<String, bool>>;

  void resetForAccountChange() {
    _generation++;
    remoteRequest = const RequestInitial<Map<String, bool>>();
    emit(const {
      'verification': true,
      'lectures': true,
      'quizzes': true,
      'discussions': true,
      'announcements': true,
    });
  }

  Future<void> refreshRemote() async {
    if (_mode != ApiRuntimeMode.real || _gateway == null) return;
    final generation = ++_generation;
    remoteRequest = const RequestLoading<Map<String, bool>>();
    emit({...state});
    final result = await _gateway.notificationPreferences();
    if (isClosed || generation != _generation) return;
    result.fold((failure) {
      remoteRequest = RequestFailure<Map<String, bool>>(failure);
      emit({...state});
    }, (data) {
      final values = <String, bool>{};
      for (final key in state.keys) {
        final value = data[key];
        if (value is! bool) {
          remoteRequest = const RequestFailure<Map<String, bool>>(
              ServerFailure('Invalid notification preferences response.'));
          emit({...state});
          return;
        }
        values[key] = value;
      }
      remoteRequest = RequestSuccess<Map<String, bool>>(values);
      emit(values);
    });
  }

  Future<void> restore() async {
    try {
      final preferences = await _load();
      if (isClosed) return;
      emit({
        for (final entry in state.entries)
          entry.key:
              preferences.getBool('$storagePrefix${entry.key}') ?? entry.value,
      });
    } catch (error, stackTrace) {
      AppLogger.error('Could not restore notification preferences',
          error: error, stackTrace: stackTrace, category: LogCategory.app);
    }
  }

  Future<void> setEnabled(String key, bool enabled) async {
    if (!state.containsKey(key)) return;
    if (_mode == ApiRuntimeMode.real) {
      if (!canEdit) return;
      final gateway = _gateway;
      if (gateway == null) return;
      final generation = _generation;
      final previous = state;
      final next = {...state, key: enabled};
      remoteRequest = const RequestLoading<Map<String, bool>>();
      emit(next);
      final result = await gateway.updateNotificationPreferences(next);
      if (isClosed || generation != _generation) return;
      result.fold((failure) {
        remoteRequest = RequestFailure<Map<String, bool>>(failure);
        emit(previous);
      }, (data) {
        final confirmed = <String, bool>{};
        for (final entry in next.entries) {
          confirmed[entry.key] =
              data[entry.key] is bool ? data[entry.key] as bool : entry.value;
        }
        remoteRequest = RequestSuccess<Map<String, bool>>(confirmed);
        emit(confirmed);
      });
      return;
    }
    emit({...state, key: enabled});
    try {
      final preferences = await _load();
      await preferences.setBool('$storagePrefix$key', enabled);
    } catch (error, stackTrace) {
      AppLogger.error('Could not save notification preferences',
          error: error, stackTrace: stackTrace, category: LogCategory.app);
    }
  }
}
