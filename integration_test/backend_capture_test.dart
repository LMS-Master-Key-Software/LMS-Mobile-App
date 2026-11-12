import 'dart:convert';
import 'dart:io';

import 'package:cources/src/app.dart';
import 'package:cources/src/config/app_config.dart';
import 'package:cources/src/features/auth/presentation/providers/auth_bloc.dart';
import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/courses/data/repositories/mock_course_repository.dart';
import 'package:cources/src/features/courses/presentation/bloc/course_bloc.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_api_cubit.dart';
import 'package:cources/src/features/dental/domain/course_entitlement.dart';
import 'package:cources/src/features/dental/data/repositories/api_candidate_backend_repository.dart';
import 'package:cources/src/features/dental/domain/repositories/candidate_backend_repository.dart';
import 'package:cources/src/features/learning/data/repositories/mock_learning_repository.dart';
import 'package:cources/src/features/learning/presentation/bloc/learning_bloc.dart';
import 'package:cources/src/features/profile/data/repositories/demo_account_requests_repository.dart';
import 'package:cources/src/features/profile/presentation/bloc/account_requests_cubit.dart';
import 'package:cources/src/features/profile/presentation/bloc/notification_preferences_cubit.dart';
import 'package:cources/src/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:cources/src/features/study/presentation/bloc/study_cubit.dart';
import 'package:cources/src/routing/app_router.dart';
import 'package:cources/src/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:cources/src/features/splash/presentation/screens/splash_screen.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
import 'package:cources/src/services/api/candidate_api_gateway.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/auth_test_helpers.dart';

// Captures the actual Flutter renderer on a simulator. Fixture auth and dental
// state are local test-only providers; no production identity or API is used.
const _limit = int.fromEnvironment('CAPTURE_LIMIT', defaultValue: 1000);
const _only = String.fromEnvironment('CAPTURE_ONLY');
const _locale = String.fromEnvironment('CAPTURE_LOCALE', defaultValue: 'en');
const _theme = String.fromEnvironment('CAPTURE_THEME', defaultValue: 'light');
const _suffix =
    String.fromEnvironment('CAPTURE_SUFFIX', defaultValue: 'default');

typedef _Case = ({int id, String name, String route, int? tab});

const _cases = <_Case>[
  (id: 1, name: 'document_verification', route: '/dental/document', tab: null),
  (id: 2, name: 'candidate_profile', route: '/dental/profile', tab: null),
  (id: 3, name: 'profile_review', route: '/dental/profile/review', tab: null),
  (
    id: 4,
    name: 'verification_status',
    route: '/dental/verification',
    tab: null
  ),
  (id: 5, name: 'candidate_welcome', route: '/dental/welcome', tab: null),
  (id: 6, name: 'forgot_password', route: '/forgot-password', tab: null),
  (id: 7, name: 'login', route: '/login', tab: null),
  (id: 8, name: 'onboarding', route: '/onboarding?replay=1', tab: null),
  (
    id: 9,
    name: 'change_password',
    route: '/profile/change-password',
    tab: null
  ),
  (id: 10, name: 'reset_password', route: '/reset-password', tab: null),
  (id: 11, name: 'signup', route: '/signup', tab: null),
  (id: 12, name: 'splash', route: '/splash', tab: null),
  (id: 13, name: 'verify_email', route: '/verify-email', tab: null),
  (id: 14, name: 'dental_home_tab', route: '/', tab: 0),
  (id: 15, name: 'dental_level_tab', route: '/', tab: 1),
  (id: 16, name: 'dental_learning_tab', route: '/', tab: 2),
  (id: 17, name: 'dental_discussions_tab', route: '/', tab: 3),
  (id: 18, name: 'dental_profile_tab', route: '/', tab: 4),
  (id: 19, name: 'dental_dashboard', route: '/dental/dashboard', tab: null),
  (
    id: 20,
    name: 'learning_history',
    route: '/dental/learning-history',
    tab: null
  ),
  (id: 21, name: 'level_library', route: '/dental/level/1', tab: null),
  (
    id: 22,
    name: 'course_details',
    route: '/dental/module/foundations',
    tab: null
  ),
  (id: 23, name: 'my_level', route: '/dental/my-level', tab: null),
  (
    id: 24,
    name: 'content_protection',
    route: '/dental/content-protection',
    tab: null
  ),
  (
    id: 25,
    name: 'lecture_details',
    route: '/dental/module/foundations/lecture/anatomy',
    tab: null
  ),
  (
    id: 26,
    name: 'player',
    route: '/dental/module/foundations/lecture/anatomy/player',
    tab: null
  ),
  (
    id: 27,
    name: 'lecture_quiz',
    route: '/dental/module/foundations/lecture/anatomy/quiz',
    tab: null
  ),
  (
    id: 28,
    name: 'quiz_result',
    route: '/dental/module/foundations/lecture/anatomy/quiz/result',
    tab: null
  ),
  (
    id: 29,
    name: 'course_conversation',
    route: '/dental/module/foundations/conversation',
    tab: null
  ),
  (
    id: 30,
    name: 'lecture_ask',
    route: '/dental/module/foundations/lecture/anatomy/ask',
    tab: null
  ),
  (
    id: 31,
    name: 'ask_detail',
    route: '/dental/module/foundations/lecture/anatomy/ask/sample_anatomy_1',
    tab: null
  ),
  (
    id: 32,
    name: 'ask_compose',
    route: '/dental/module/foundations/lecture/anatomy/ask/compose',
    tab: null
  ),
  (id: 33, name: 'announcements', route: '/dental/announcements', tab: null),
  (
    id: 34,
    name: 'announcement_detail',
    route: '/dental/announcements/welcome',
    tab: null
  ),
  (id: 35, name: 'notifications', route: '/notifications', tab: null),
  (
    id: 36,
    name: 'notification_detail',
    route: '/notifications/verification',
    tab: null
  ),
  (
    id: 37,
    name: 'notification_settings',
    route: '/profile/notifications',
    tab: null
  ),
  (id: 38, name: 'about_academy', route: '/about', tab: null),
  (id: 39, name: 'auth_required', route: '/auth-required', tab: null),
  (id: 40, name: 'device_info', route: '/dental/device', tab: null),
  (id: 41, name: 'legal_terms', route: '/legal/terms', tab: null),
  (
    id: 42,
    name: 'account_deletion',
    route: '/profile/delete-account',
    tab: null
  ),
  (id: 43, name: 'edit_profile', route: '/profile/edit', tab: null),
  (id: 44, name: 'account_settings', route: '/profile/settings', tab: null),
  (id: 45, name: 'help_support', route: '/support', tab: null),
  (id: 46, name: 'contact_support', route: '/support/contact', tab: null),
  (id: 47, name: 'faq', route: '/support/faq', tab: null),
  (id: 48, name: 'application_status', route: '/status/server', tab: null),
  (
    id: 49,
    name: 'update_required',
    route: '/update-required?mandatory=1',
    tab: null
  ),
  (
    id: 50,
    name: 'unknown_route',
    route: '/unmatched-backend-handoff-route',
    tab: null
  ),
  (
    id: 26,
    name: 'player_fullscreen',
    route: '/dental/module/foundations/lecture/anatomy/fullscreen',
    tab: null
  ),
  (id: 41, name: 'legal_privacy', route: '/legal/privacy', tab: null),
];

Future<void> main() async {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('backend handoff simulator screenshots', (tester) async {
    SharedPreferences.setMockInitialValues({});
    dotenv.loadFromString(
        isOptional: true, mergeWith: const {'API_MODE': 'mock'});
    await AppConfig.init();
    await EasyLocalization.ensureInitialized();
    final auth = FakeAuthRepository()..restoredUser = verifiedUser;
    final backendClient = BackendApiClient();
    final gateway = CandidateApiGateway(backendClient);
    final candidate = CandidateCubit();
    final tabs = CourseBloc(const MockCourseRepository());
    final output =
        await Directory('${Directory.systemTemp.path}/mka_backend_capture')
            .create(recursive: true);
    final manifest = <Map<String, Object?>>[];
    appRouter.go(_only == '12' ? '/splash' : '/onboarding?replay=1');
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      saveLocale: false,
      startLocale: const Locale(_locale),
      child: MultiRepositoryProvider(
          providers: [
            RepositoryProvider<BackendApiClient>.value(value: backendClient),
            RepositoryProvider<CandidateApiGateway>.value(value: gateway),
            RepositoryProvider<CandidateBackendRepository>(
                create: (_) => ApiCandidateBackendRepository(backendClient)),
          ],
          child: MultiBlocProvider(
              providers: [
                BlocProvider<SessionBloc>(
                    create: (_) => SessionBloc(repository: auth)),
                BlocProvider<AuthBloc>(
                    create: (_) => AuthBloc(repository: auth)),
                BlocProvider<CourseBloc>.value(value: tabs),
                BlocProvider<LearningBloc>(
                    create: (_) => LearningBloc(const MockLearningRepository(),
                        const MockCourseRepository())),
                BlocProvider<ProfileCubit>(create: (_) => ProfileCubit()),
                BlocProvider<CandidateCubit>.value(value: candidate),
                BlocProvider<CandidateApiCubit>(
                    create: (_) => CandidateApiCubit(gateway)),
                BlocProvider<StudyCubit>(create: (_) => StudyCubit()),
                BlocProvider<NotificationPreferencesCubit>(
                    create: (_) =>
                        NotificationPreferencesCubit(gateway: gateway)),
                BlocProvider<AccountRequestsCubit>(
                    create: (_) => AccountRequestsCubit(
                        repository: const DemoAccountRequestsRepository(),
                        demo: true)),
              ],
              child: BlocProvider<ThemeCubit>(
                create: (_) => ThemeCubit(
                  initialThemeMode:
                      _theme == 'dark' ? ThemeMode.dark : ThemeMode.light,
                ),
                lazy: false,
                child: const App(),
              ))),
    ));
    if (_only == '12') {
      await tester.pump(const Duration(milliseconds: 1100));
      if (find.byType(SplashScreen).evaluate().isEmpty) {
        throw StateError('Splash redirected before cold-start capture');
      }
      const filename = 'S012_splash_fixture_$_suffix.png';
      final bytes = await binding.takeScreenshot(filename);
      await File('${output.path}/$filename').writeAsBytes(bytes, flush: true);
      // ignore: avoid_print
      print('CAPTURED $filename');
      await auth.dispose();
      return;
    }
    await tester.pumpAndSettle();
    candidate.setDemoScenario(VerificationStatus.approved, level: 1);
    candidate.activateDemoCourse('foundations');
    candidate.savePosition('anatomy', 90);
    candidate.submitQuiz('anatomy', [0, 1]);

    if (_only == 'settings') {
      Future<void> capture(String filename) async {
        await tester.pumpAndSettle(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 300));
        final exception = tester.takeException();
        if (exception != null) throw exception;
        final bytes = await binding.takeScreenshot(filename);
        await File('${output.path}/$filename').writeAsBytes(bytes, flush: true);
        // ignore: avoid_print
        print('CAPTURED $filename');
      }

      appRouter.go('/');
      await tester.pumpAndSettle(const Duration(milliseconds: 100));
      tabs.add(const CourseTabChanged(4));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      final appContext = tester.element(find.byType(App));
      final theme = appContext.read<ThemeCubit>();

      await theme.setDarkMode(false);
      await appContext.setLocale(const Locale('en'));
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      await capture('profile_prefs_light_en.png');

      await theme.setDarkMode(true);
      await capture('profile_prefs_dark_en.png');

      await theme.setDarkMode(false);
      await appContext.setLocale(const Locale('ar'));
      await capture('profile_prefs_light_ar.png');

      await theme.setDarkMode(true);
      await capture('profile_prefs_dark_ar.png');

      await theme.setDarkMode(false);
      await appContext.setLocale(const Locale('en'));
      await auth.dispose();
      return;
    }

    for (final entry in _cases
        .where((item) => _only.isEmpty || _only == item.id.toString())
        .take(_limit)) {
      try {
        appRouter.go(entry.route);
        if (entry.id == 12) {
          await tester.pump(const Duration(milliseconds: 200));
          if (find.byType(SplashScreen).evaluate().isEmpty) {
            throw StateError('Splash redirected before the screenshot');
          }
        } else {
          await tester.pumpAndSettle(const Duration(milliseconds: 100));
        }
        if (entry.tab case final index?) {
          tabs.add(CourseTabChanged(index));
          await tester.pumpAndSettle(const Duration(milliseconds: 100));
        }
        if (entry.id != 12) {
          await tester.pump(const Duration(milliseconds: 600));
        }
        final exception = tester.takeException();
        if (exception != null) throw exception;
        final filename =
            'S${entry.id.toString().padLeft(3, '0')}_${entry.name}_fixture_$_suffix.png';
        final bytes = await binding.takeScreenshot(filename);
        await File('${output.path}/$filename').writeAsBytes(bytes, flush: true);
        manifest.add({
          'id': entry.id,
          'name': entry.name,
          'route': entry.route,
          'file': filename,
          'fixture': true,
          'state': 'default',
          'status': 'captured'
        });
        // ignore: avoid_print
        print('CAPTURED $filename');
      } catch (error) {
        manifest.add({
          'id': entry.id,
          'name': entry.name,
          'route': entry.route,
          'fixture': true,
          'status': 'failed',
          'reason': '$error'
        });
        // ignore: avoid_print
        print(
            'CAPTURE_FAILED S${entry.id.toString().padLeft(3, '0')} ${entry.name}: $error');
      }
    }
    if (_only == 'states') {
      Future<void> captureState(int id, String name, String route, String state,
          {void Function()? prepare, String? tapLabel, int? tab}) async {
        try {
          prepare?.call();
          appRouter.go('/dental/dashboard');
          await tester.pumpAndSettle(const Duration(milliseconds: 100));
          appRouter.go(route);
          await tester.pumpAndSettle(const Duration(milliseconds: 100));
          await tester.pump(const Duration(milliseconds: 500));
          if (id == 26 && tapLabel != null) {
            // ignore: avoid_print
            print('PLAYER_FIXTURE status=${candidate.state.status} '
                'device=${candidate.state.device} '
                'entitlement=${candidate.state.entitlementStatus('foundations')} '
                'scrollables=${find.byType(Scrollable).evaluate().length} '
                'label=${find.text(tapLabel, skipOffstage: false).evaluate().length}');
          }
          if (tab != null) {
            tabs.add(CourseTabChanged(tab));
            await tester.pumpAndSettle(const Duration(milliseconds: 100));
          }
          if (tapLabel != null) {
            final target = find.text(tapLabel, skipOffstage: false).last;
            await tester.ensureVisible(target);
            await tester.tap(target);
            await tester.pumpAndSettle(const Duration(milliseconds: 100));
          }
          final exception = tester.takeException();
          if (exception != null) throw exception;
          final filename =
              'S${id.toString().padLeft(3, '0')}_${name}_fixture_${state}_$_suffix.png';
          final bytes = await binding.takeScreenshot(filename);
          await File('${output.path}/$filename')
              .writeAsBytes(bytes, flush: true);
          manifest.add({
            'id': id,
            'name': name,
            'route': route,
            'file': filename,
            'fixture': true,
            'state': state,
            'status': 'captured'
          });
          // ignore: avoid_print
          print('CAPTURED $filename');
        } catch (error) {
          // ignore: avoid_print
          print('CAPTURE_FAILED S$id $name $state: $error');
        }
      }

      void resetApproved({bool activate = true}) {
        candidate.setDemoScenario(VerificationStatus.pending);
        candidate.setDemoScenario(VerificationStatus.approved, level: 1);
        candidate.setDemoDevice(DeviceStatus.current);
        if (activate) candidate.activateDemoCourse('foundations');
      }

      await captureState(
          4, 'verification_status', '/dental/verification', 'pending',
          prepare: () => candidate.setDemoScenario(VerificationStatus.pending));
      await captureState(
          4, 'verification_status', '/dental/verification', 'rejected',
          prepare: () =>
              candidate.setDemoScenario(VerificationStatus.rejected));
      await captureState(23, 'my_level', '/dental/my-level', 'unassigned',
          prepare: () => candidate.setDemoScenario(VerificationStatus.pending));
      await captureState(
          22, 'course_details', '/dental/module/foundations', 'locked',
          prepare: () => resetApproved(activate: false));
      await captureState(
          22, 'course_details', '/dental/module/foundations', 'expired',
          prepare: () {
        resetApproved();
        candidate.setDemoCourseStatus(
            'foundations', CourseEntitlementStatus.expired);
      });
      await captureState(
          21, 'level_library', '/dental/level/2', 'unauthorized_level',
          prepare: resetApproved);
      await captureState(
          26,
          'player',
          '/dental/module/foundations/lecture/anatomy/player',
          'device_mismatch', prepare: () {
        resetApproved();
        candidate.setDemoDevice(DeviceStatus.mismatch);
      });
      for (final mode in ['loading', 'connectionError', 'expired']) {
        await captureState(26, 'player',
            '/dental/module/foundations/lecture/anatomy/player', mode,
            prepare: resetApproved, tapLabel: mode);
      }
      await captureState(27, 'lecture_quiz',
          '/dental/module/foundations/lecture/anatomy/quiz', 'questions',
          prepare: resetApproved, tapLabel: 'Start quiz');
      await captureState(16, 'dental_learning_tab', '/', 'empty',
          prepare: () => resetApproved(activate: false), tab: 2);
    }
    await File('${output.path}/manifest.json')
        .writeAsString(const JsonEncoder.withIndent('  ').convert(manifest));
    // ignore: avoid_print
    print('CAPTURE_DIR ${output.path}');
    await auth.dispose();
  });
}
