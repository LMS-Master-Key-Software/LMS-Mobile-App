import 'package:cources/src/app.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/dental/domain/course_entitlement.dart';
import 'package:cources/src/features/dental/presentation/screens/level_screens.dart';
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

  testWidgets(
      'unsubscribed direct routes stay locked and revocation closes player',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final auth = FakeAuthRepository()..restoredUser = verifiedUser;
    addTearDown(auth.dispose);
    appRouter.go(AppRoutes.onboarding);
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
    final candidate = tester.element(find.byType(App)).read<CandidateCubit>();
    candidate.setDemoScenario(VerificationStatus.approved, level: 1);
    candidate.activateDemoCourse('foundations');
    appRouter.goNamed('dentalModule', pathParameters: {'id': 'assessment'});
    await tester.pumpAndSettle();
    expect(find.byType(DentalModuleScreen), findsOneWidget);
    expect(find.text('Course not activated'), findsOneWidget);
    for (final route in [
      'dentalLecture',
      'dentalPlayer',
      'dentalQuiz',
      'dentalAsk'
    ]) {
      appRouter.goNamed(route,
          pathParameters: {'module': 'assessment', 'lecture': 'history'});
      await tester.pumpAndSettle();
      expect(find.text('Course not activated'), findsOneWidget);
    }
    appRouter
        .goNamed('dentalConversation', pathParameters: {'id': 'assessment'});
    await tester.pumpAndSettle();
    expect(find.text('Course not activated'), findsOneWidget);
    appRouter.goNamed('dentalPlayer',
        pathParameters: {'module': 'foundations', 'lecture': 'anatomy'});
    await tester.pumpAndSettle();
    expect(find.text('Simulated playback controls'), findsOneWidget);
    candidate.setDemoCourseStatus(
        'foundations', CourseEntitlementStatus.revoked);
    await tester.pumpAndSettle();
    expect(find.text('Course access revoked'), findsOneWidget);
    expect(find.text('Simulated playback controls'), findsNothing);
  });
}
