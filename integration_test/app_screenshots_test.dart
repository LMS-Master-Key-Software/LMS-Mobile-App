import 'package:cources/src/app.dart';
import 'package:cources/src/config/app_config.dart';
import 'package:cources/src/features/courses/presentation/bloc/course_bloc.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/routing/app_router.dart';
import 'package:cources/src/shared/wrappers/state_wrapper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/auth_test_helpers.dart';

/// Walks the app on a simulator and captures every screen.
///
/// Unlike the older `backend_capture_test`, this mounts the production
/// [StateWrapper], so the capture uses the same provider tree the app ships
/// with and cannot drift out of date as cubits are added.
///
/// Identity is a local fake and content comes from `assets/mock_api`; no
/// production account or API is touched.
const _theme = String.fromEnvironment('CAPTURE_THEME', defaultValue: 'light');

typedef _Shot = ({String name, String route, int? tab});

const _shots = <_Shot>[
  // ---- before sign-in ----
  (name: '01_onboarding', route: '/onboarding?replay=1', tab: null),
  (name: '02_login', route: '/login', tab: null),
  (name: '03_forgot_password', route: '/forgot-password', tab: null),
  (name: '04_verify_email', route: '/verify-email', tab: null),
  (name: '05_reset_password', route: '/reset-password', tab: null),
  (name: '06_first_login_password', route: '/account/first-password', tab: null),

  // ---- the four navigation tabs ----
  (name: '10_tab_home', route: '/', tab: 0),
  (name: '11_tab_learning', route: '/', tab: 1),
  (name: '12_tab_discussions', route: '/', tab: 2),
  (name: '13_tab_profile', route: '/', tab: 3),

  // ---- the level tree ----
  (name: '20_my_learning', route: '/learning', tab: null),
  (name: '21_level_details', route: '/academy/levels/lvl_1', tab: null),
  (name: '22_level_completed', route: '/academy/levels/lvl_1/completed', tab: null),
  (name: '23_module', route: '/dental/module/mod_foundations', tab: null),
  (
    name: '24_lecture',
    route: '/dental/module/mod_foundations/lecture/lec_anatomy',
    tab: null
  ),
  (
    name: '25_lecture_ask',
    route: '/dental/module/mod_foundations/lecture/lec_anatomy/ask',
    tab: null
  ),
  (
    name: '26_lecture_attachments',
    route: '/dental/module/mod_foundations/lecture/lec_anatomy/attachments',
    tab: null
  ),
  (
    name: '27_lecture_comments',
    route: '/dental/module/mod_foundations/lecture/lec_anatomy/comments',
    tab: null
  ),
  (
    name: '28_module_discussions',
    route: '/dental/module/mod_foundations/discussions',
    tab: null
  ),

  // ---- account state ----
  (name: '30_account_suspended', route: '/account/suspended', tab: null),
  (name: '31_device_limit', route: '/account/device-limit', tab: null),
  (name: '32_auth_required', route: '/auth-required', tab: null),
  (name: '33_device_info', route: '/dental/device', tab: null),
  (name: '34_device_change', route: '/academy/device-change', tab: null),

  // ---- profile and settings ----
  (name: '40_edit_profile', route: '/profile/edit', tab: null),
  (name: '41_account_settings', route: '/profile/settings', tab: null),
  (name: '42_change_password', route: '/profile/change-password', tab: null),
  (name: '43_notification_settings', route: '/profile/notifications', tab: null),
  (name: '44_complete_profile', route: '/account/complete-profile', tab: null),

  // ---- notifications and certificates ----
  (name: '50_notifications', route: '/notifications', tab: null),
  (name: '51_notifications_inbox', route: '/academy/notifications', tab: null),
  (name: '52_certificates', route: '/academy/certificates', tab: null),

  // ---- support and legal ----
  (name: '60_help_support', route: '/support', tab: null),
  (name: '61_faq', route: '/support/faq', tab: null),
  (name: '62_contact_support', route: '/support/contact', tab: null),
  (name: '63_about', route: '/about', tab: null),
  (name: '64_terms', route: '/legal/terms', tab: null),
  (name: '65_privacy', route: '/legal/privacy', tab: null),

  // ---- error and edge states ----
  (name: '70_application_status', route: '/status/server', tab: null),
  (name: '71_update_required', route: '/update-required?mandatory=1', tab: null),
  (name: '72_unknown_route', route: '/no-such-route', tab: null),
];

Future<void> main() async {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture every screen in $_theme', (tester) async {
    SharedPreferences.setMockInitialValues({});
    dotenv.loadFromString(
      isOptional: true,
      mergeWith: const {'API_MODE': 'mock'},
    );
    await AppConfig.init();
    await EasyLocalization.ensureInitialized();

    final auth = FakeAuthRepository()..restoredUser = verifiedUser;
    addTearDown(auth.dispose);

    appRouter.go('/onboarding?replay=1');
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      startLocale: const Locale('en'),
      child: StateWrapper(
        authRepository: auth,
        initialThemeMode:
            _theme == 'dark' ? ThemeMode.dark : ThemeMode.light,
        child: const App(),
      ),
    ));
    await tester.pumpAndSettle();

    // Mock mode still gates the tabs on candidate verification state, so put
    // the demo candidate in the approved state the fixtures describe.
    final appContext = tester.element(find.byType(App));
    appContext
        .read<CandidateCubit>()
        .setDemoScenario(VerificationStatus.approved, level: 1);
    appContext.read<CandidateCubit>().activateDemoCourse('foundations');
    await tester.pumpAndSettle();

    final tabs = appContext.read<CourseBloc>();
    final failures = <String>[];

    for (final shot in _shots) {
      final filename = '${shot.name}_$_theme.png';
      try {
        appRouter.go(shot.route);
        await tester.pumpAndSettle(const Duration(milliseconds: 120));
        if (shot.tab case final index?) {
          tabs.add(CourseTabChanged(index));
          await tester.pumpAndSettle(const Duration(milliseconds: 120));
        }
        // Let skeletons resolve into real content before the frame is taken.
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle(const Duration(milliseconds: 120));
        tester.takeException();

        await binding.takeScreenshot(filename);
        // ignore: avoid_print
        print('CAPTURED $filename');
      } catch (error) {
        failures.add('$filename: $error');
        // ignore: avoid_print
        print('SKIPPED $filename -> $error');
      }
    }

    if (failures.isNotEmpty) {
      // ignore: avoid_print
      print('--- ${failures.length} screen(s) could not be captured ---');
      for (final line in failures) {
        // ignore: avoid_print
        print(line);
      }
    }
    // Every screen must render; a failing test also discards the frames.
    expect(failures, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 20)));
}
