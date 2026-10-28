import 'package:cources/src/app.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/dental/presentation/screens/candidate_screens.dart';
import 'package:cources/src/features/dental/presentation/screens/level_screens.dart';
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

  testWidgets('candidate demo profile and verification navigation',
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
    appRouter.go(AppRoutes.candidateWelcome);
    await tester.pumpAndSettle();
    expect(find.byType(CandidateWelcomeScreen), findsOneWidget);
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.byType(CandidateWelcomeScreen), findsOneWidget);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tester.dragUntilVisible(find.text('Explore candidate demo'),
        find.byType(Scrollable).last, const Offset(0, -220));
    await tester.tap(find.text('Explore candidate demo'));
    await tester.pumpAndSettle();
    expect(find.byType(CandidateProfileScreen), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Sara Ali');
    await tester.enterText(
        find.byType(TextFormField).at(1), 'sara@example.test');
    await tester.ensureVisible(find.text('Review profile'));
    await tester.tap(find.text('Review profile'));
    await tester.pumpAndSettle();
    expect(find.byType(CandidateProfileReviewScreen), findsOneWidget);
    await tester.tap(find.text('Continue to document verification'));
    await tester.pumpAndSettle();
    expect(find.byType(DocumentVerificationScreen), findsOneWidget);
    await tester.tap(find.text('student_identity_demo.pdf').first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).last, const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit demo document'));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.text('Cancel'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(DocumentVerificationScreen), findsOneWidget);
    final candidate = tester.element(find.byType(App)).read<CandidateCubit>();
    expect(candidate.state.status, VerificationStatus.notSubmitted);
    await tester.tap(find.text('Submit demo document'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(VerificationStatusScreen), findsOneWidget);
    expect(find.text('Review pending'), findsWidgets);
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
          value: candidate, child: const MaterialApp(home: MyLevelScreen())),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(MyLevelScreen), findsOneWidget);
    expect(find.text('No level assigned yet'), findsOneWidget);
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
