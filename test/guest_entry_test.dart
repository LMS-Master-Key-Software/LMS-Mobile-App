import 'package:cources/src/app.dart';
import 'package:cources/src/features/dental/presentation/screens/candidate_screens.dart';
import 'package:cources/src/shared/wrappers/state_wrapper.dart';
import 'auth_test_helpers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  initializeMockApiRuntime();

  testWidgets('authenticated fixture opens candidate registration',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final auth = FakeAuthRepository()..restoredUser = verifiedUser;
    addTearDown(auth.dispose);
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      child: StateWrapper(authRepository: auth, child: const App()),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(CandidateWelcomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
