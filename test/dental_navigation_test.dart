import 'package:cources/src/app.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/dental/presentation/screens/candidate_screens.dart';
import 'package:cources/src/features/dental/presentation/widgets/dental_access_gate.dart';
import 'package:cources/src/routing/app_router.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/shared/wrappers/state_wrapper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cources/src/theme/theme.dart';
import 'auth_test_helpers.dart';

void main() {
  initializeMockApiRuntime();

  testWidgets('candidate demo has no self-registration action', (tester) async {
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
    await settleLocalization(tester);
    appRouter.go(AppRoutes.candidateWelcome);
    await tester.pumpAndSettle();
    expect(find.byType(CandidateWelcomeScreen), findsOneWidget);
    expect(find.text('Sign Up'), findsNothing);
  });

  testWidgets('unassigned candidate sees level waiting state', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final candidate = CandidateCubit();
    addTearDown(candidate.close);
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      child: BlocProvider.value(
          value: candidate,
          child: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (context, _) => MaterialApp(
                  theme: buildLightTheme(primaryColorHex: '#12304A'),
                  home: const DentalAccessGate(
                      level: 1, child: Text('PROTECTED'))))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('PROTECTED'), findsNothing);
    expect(candidate.state.canBrowseLevel(1), false);
    candidate.setDemoScenario(VerificationStatus.approved, level: 1);
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      child: BlocProvider.value(
          value: candidate,
          child: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (context, _) => MaterialApp(
                  theme: buildLightTheme(primaryColorHex: '#12304A'),
                  home: const DentalAccessGate(
                      level: 2, child: Text('PROTECTED'))))),
    ));
    await tester.pumpAndSettle();
    expect(find.text('PROTECTED'), findsNothing);
    expect(find.text('Different level'), findsOneWidget);
  });
}
