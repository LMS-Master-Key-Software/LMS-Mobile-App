import 'package:cources/src/app.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/routing/app_router.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/shared/wrappers/state_wrapper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_test_helpers.dart';

/// Mounts the real app with a signed-in candidate and returns its cubit.
Future<CandidateCubit> _pumpApp(WidgetTester tester) async {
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
  await settleLocalization(tester);
  final candidate = tester.element(find.byType(App)).read<CandidateCubit>();
  candidate.setDemoScenario(VerificationStatus.approved, level: 1);
  candidate.activateDemoCourse('foundations');
  return candidate;
}

void main() {
  testWidgets('question details shows replies but no reply input',
      (tester) async {
    final candidate = await _pumpApp(tester);
    final post = candidate.state.asks['anatomy']!.first;

    appRouter.goNamed('dentalAskDetail', pathParameters: {
      'module': 'foundations',
      'lecture': 'anatomy',
      'post': post.id,
    });
    await tester.pumpAndSettle();

    expect(find.text(post.text), findsOneWidget);
    expect(find.text('Replies'), findsOneWidget);
    // Replies are instructor-authored and read-only for students.
    expect(find.text('Instructor'), findsWidgets);
    expect(find.text('Add reply'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    // Reporting stays available.
    expect(find.text('Report content'), findsOneWidget);
  });
}
