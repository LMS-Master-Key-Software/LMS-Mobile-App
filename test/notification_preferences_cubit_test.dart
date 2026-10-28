import 'package:cources/src/features/profile/presentation/bloc/notification_preferences_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('notification selections persist and restore independently', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final first = NotificationPreferencesCubit();
    await first.restore();
    await first.setEnabled('quizzes', false);
    expect(first.state['quizzes'], isFalse);
    expect(first.state['lectures'], isTrue);
    await first.close();

    final second = NotificationPreferencesCubit();
    await second.restore();
    expect(second.state['quizzes'], isFalse);
    expect(second.state['lectures'], isTrue);
    await second.close();
  });

  test('unknown categories cannot mutate preferences', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final cubit = NotificationPreferencesCubit();
    await cubit.restore();
    final original = cubit.state;
    await cubit.setEnabled('unknown', false);
    expect(cubit.state, original);
    await cubit.close();
  });
}
