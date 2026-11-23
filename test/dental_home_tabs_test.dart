import 'package:cources/src/app.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/dental/presentation/screens/level_details_screen.dart';
import 'package:cources/src/features/dental/presentation/screens/my_learning_screen.dart';
import 'package:cources/src/features/home/presentation/screens/home_page.dart';
import 'package:cources/src/features/profile/presentation/widgets/candidate_profile_panel.dart';
import 'package:cources/src/routing/app_router.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/shared/wrappers/state_wrapper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_test_helpers.dart';

/// The navigation tabs now read `GET /v1/my-levels` only.
///
/// In mock mode that resolves to `assets/mock_api/learning.json`:
///
///   lvl_1  "Level 1 — Foundations"       (unlocked)
///     mod_foundations  "Dental Foundations"
///     mod_assessment   "Patient Assessment"
///   lvl_2  "Level 2 — Clinical Practice"  (locked)
///
/// The previous version of this test asserted the local `DentalCatalog`
/// titles. That catalog is no longer read by any tab.
Future<CandidateCubit> _pumpHome(WidgetTester tester) async {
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
  appRouter.go(AppRoutes.home);
  await tester.pumpAndSettle();
  expect(find.byType(HomePage), findsOneWidget);

  final candidate =
      BlocProvider.of<CandidateCubit>(tester.element(find.byType(HomePage)));
  candidate.setDemoScenario(VerificationStatus.approved, level: 1);
  await tester.pumpAndSettle();
  return candidate;
}

void main() {
  initializeMockApiRuntime();

  // One sequential walk: `appRouter` is a global singleton, so separate
  // testWidgets cases would leak router state into each other.
  testWidgets('the navigation tabs run on the level tree only', (tester) async {
    await _pumpHome(tester);

    // ---- Home tab: levels, not local catalog modules ----------------------
    expect(find.text('Level 1 — Foundations'), findsWidgets);
    expect(find.text('Level 2 — Clinical Practice'), findsWidgets);
    expect(find.text('Oral anatomy and landmarks'), findsNothing);
    expect(find.text('Restorative Decision Making'), findsNothing);

    // ---- Learning tab: the level tree itself ------------------------------
    await tester.tap(find.text('My Learning').last);
    await tester.pumpAndSettle();
    expect(find.byType(AcademyLearningView), findsOneWidget);
    expect(find.text('Level 1 — Foundations'), findsOneWidget);
    expect(find.text('Dental Foundations'), findsOneWidget);
    expect(find.text('Patient Assessment'), findsOneWidget);

    // ---- Opening a level starts it ----------------------------------------
    final openLevel = find.byKey(const Key('open-level-lvl_1'));
    await tester.ensureVisible(openLevel);
    await tester.pumpAndSettle();
    await tester.tap(openLevel);
    await tester.pumpAndSettle();

    // `pushNamed` is an imperative push, so the matched location stays `/`.
    // Assert on the widget tree instead, which is the stronger check.
    expect(find.byType(LevelDetailsScreen), findsOneWidget);
    // POST /v1/levels/lvl_1/start resolved: the server-owned progress panel
    // is rendered rather than a skeleton or a "not started" placeholder.
    expect(find.byKey(const Key('level-progress-in-progress')), findsOneWidget);
    expect(find.byKey(const Key('level-progress-not-started')), findsNothing);

    // ---- Back to the tabs --------------------------------------------------
    appRouter.go(AppRoutes.home);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discussions').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // ---- Discussions tab: announcements lead, conversation is gone --------
    // The announcements endpoint is not delivered, so the repository answers
    // with an empty list and the section shows its real empty state. No
    // fixture content is invented to fill it.
    expect(find.text('Announcements'), findsOneWidget);
    expect(find.byKey(const Key('announcements-empty')), findsOneWidget);
    expect(find.text('No announcements yet'), findsOneWidget);
    // Course conversation was removed at the client's request: they use
    // WhatsApp for it.
    expect(find.text('Course conversation'), findsNothing);

    await tester.tap(find.text('Profile').last);
    await tester.pumpAndSettle();
    // The Profile tab now leads with the `GET /v1/me` panel (name, email,
    // phone, status, location), so the link list starts below the fold on a
    // 390x844 viewport and has to be scrolled into view.
    expect(find.byType(CandidateProfilePanel), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Device access'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Device access'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
