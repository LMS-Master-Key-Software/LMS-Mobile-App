import 'package:cources/src/app.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/home/presentation/screens/home_page.dart';
import 'package:cources/src/routing/app_router.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/shared/wrappers/state_wrapper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_test_helpers.dart';

void main() {
  initializeMockApiRuntime();

  testWidgets('five Dental tabs follow assigned level and local progress',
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
    appRouter.go(AppRoutes.home);
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
    final candidate =
        BlocProvider.of<CandidateCubit>(tester.element(find.byType(HomePage)));
    candidate.setDemoScenario(VerificationStatus.approved, level: 1);
    candidate.activateDemoCourse('foundations');
    candidate.savePosition('anatomy', 90);
    candidate.completeLecture('anatomy');
    await tester.pumpAndSettle();
    expect(find.text('Oral anatomy and landmarks'), findsWidgets);
    await tester.tap(find.text('My Level').last);
    await tester.pumpAndSettle();
    expect(find.text('Dental Foundations'), findsOneWidget);
    expect(find.text('Restorative Decision Making'), findsNothing);
    await tester.tap(find.text('My Learning').last);
    await tester.pumpAndSettle();
    expect(find.text('Oral anatomy and landmarks'), findsOneWidget);
    await tester.tap(find.text('Discussions').last);
    await tester.pumpAndSettle();
    expect(find.text('Lecture Ask'), findsWidgets);
    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    expect(find.text('Device access'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
