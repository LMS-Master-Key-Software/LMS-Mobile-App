import 'dart:convert';

import 'package:cources/src/features/assessments/domain/entities/assessment_result.dart';
import 'package:cources/src/features/assessments/domain/entities/assessment.dart';
import 'package:cources/src/features/assessments/domain/entities/assessment_attempt.dart';
import 'package:cources/src/features/assessments/domain/entities/assessment_review.dart';
import 'package:cources/src/features/assessments/domain/repositories/assessment_repository.dart';
import 'package:cources/src/features/assessments/domain/usecases/assessment_usecases.dart';
import 'package:cources/src/features/assessments/presentation/bloc/assessment_result_cubit.dart';
import 'package:cources/src/features/assessments/presentation/screens/assessment_result_screen.dart';
import 'package:cources/src/features/dental/domain/repositories/academy_repositories.dart';
import 'package:cources/src/features/dental/presentation/bloc/level_progress_cubit.dart';
import 'package:cources/src/features/dental/presentation/screens/level_completion_screen.dart';
import 'package:cources/src/routing/app_routes.dart';
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/theme/theme.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:cources/src/utils/typedefs.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader(this.translations);

  final Map<String, dynamic> translations;

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      translations;
}

Map<String, dynamic> _translations = const {};

/// Catalog repository that serves one scripted level progress answer.
class _FakeCatalogRepository implements LearningCatalogRepository {
  _FakeCatalogRepository({this.progress});

  LevelProgressDto? progress;

  /// Set to drive the failure branches.
  Failure? failure;

  int startCalls = 0;
  int progressCalls = 0;

  @override
  FutureEither<LevelProgressDto> startLevel(String levelId) async {
    startCalls++;
    final current = failure;
    if (current != null) return left(current);
    return right(progress ??
        LevelProgressDto(
          status: LevelProgressStatus.inProgress,
          startedAt: DateTime.utc(2026, 11, 1, 9, 15),
          releaseVersion: 1,
        ));
  }

  @override
  FutureEither<LevelProgressDto?> levelProgress(String levelId) async {
    progressCalls++;
    final current = failure;
    if (current != null) return left(current);
    return right(progress);
  }

  @override
  FutureEither<List<LevelDto>> myLearning() async => right(const []);

  @override
  FutureEither<LevelDto> level(String levelId) async =>
      left(const NotFoundFailure('not used'));

  @override
  FutureEither<ModuleDto> module(String moduleId) async =>
      left(const NotFoundFailure('not used'));

  @override
  FutureEither<LectureSummaryDto> lecture(String lectureId) async =>
      left(const NotFoundFailure('not used'));

  @override
  FutureEither<ResourceDownloadDto> resourceDownload(String resourceId) async =>
      left(const NotFoundFailure('not used'));
}

/// Assessment repository that returns one scripted result.
class _FakeAssessmentRepository implements AssessmentRepository {
  _FakeAssessmentRepository(this.scriptedResult);

  final AssessmentResult scriptedResult;

  @override
  FutureEither<AssessmentResult> result(String attemptId) async =>
      right(scriptedResult);

  @override
  FutureEither<CandidateAssessment> assessment(String assessmentId) async =>
      left(const NotFoundFailure('not used'));

  @override
  FutureEither<AssessmentAttempt> startAttempt(String assessmentId) async =>
      left(const NotFoundFailure('not used'));

  @override
  FutureEither<AssessmentAttempt> attempt(String attemptId) async =>
      left(const NotFoundFailure('not used'));

  @override
  FutureEitherVoid saveAnswer({
    required String attemptId,
    required int questionId,
    required int optionId,
  }) async =>
      right(null);

  @override
  FutureEitherVoid submitAttempt(String attemptId) async => right(null);

  @override
  FutureEither<AssessmentReview> review(String attemptId) async =>
      left(const NotFoundFailure('not used'));
}

AssessmentResult _result({required bool passed}) => AssessmentResult(
      attemptId: 'attempt-1',
      assessmentId: 'assessment-1',
      status: AssessmentAttemptStatus.graded,
      passed: passed,
      percentage: passed ? 88 : 42,
      reviewAvailable: false,
    );

Future<void> _pumpResultScreen(
  WidgetTester tester, {
  required _FakeCatalogRepository catalog,
  required AssessmentResult result,
  String? levelId = 'level-1',
}) async {
  final assessments = _FakeAssessmentRepository(result);
  final router = GoRouter(
    initialLocation: '/result',
    routes: [
      GoRoute(
        path: '/result',
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider<AssessmentResultCubit>(
              create: (_) => AssessmentResultCubit(
                getResult: GetAssessmentResult(assessments),
              ),
            ),
            BlocProvider<LevelProgressCubit>(
              create: (_) => LevelProgressCubit(catalog),
            ),
          ],
          child: AssessmentResultScreen(
            assessmentId: 'assessment-1',
            attemptId: 'attempt-1',
            levelId: levelId,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.levelCompleted,
        name: 'levelCompleted',
        builder: (context, state) => BlocProvider<LevelProgressCubit>(
          create: (_) => LevelProgressCubit(catalog),
          child: LevelCompletionScreen(
            levelId: state.pathParameters['level']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.academyLearning,
        builder: (context, state) => const Scaffold(body: Text('learning')),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    EasyLocalization(
      key: UniqueKey(),
      assetLoader: _TestAssetLoader(_translations),
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      saveLocale: false,
      child: Builder(
        builder: (context) => ScreenUtilInit(
          designSize: const Size(375, 812),
          child: MaterialApp.router(
            key: UniqueKey(),
            routerConfig: router,
            theme: buildLightTheme(primaryColorHex: '#3485FF'),
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final raw = await rootBundle.loadString('assets/translations/en.json');
    _translations = jsonDecode(raw) as Map<String, dynamic>;
  });

  testWidgets('a passing attempt triggers exactly one level progress re-check',
      (tester) async {
    final catalog = _FakeCatalogRepository(
      progress: LevelProgressDto(
        status: LevelProgressStatus.inProgress,
        startedAt: DateTime.utc(2026, 11, 1, 9, 15),
        releaseVersion: 1,
      ),
    );

    await _pumpResultScreen(
      tester,
      catalog: catalog,
      result: _result(passed: true),
    );

    expect(catalog.progressCalls, 1);
    // Still in progress: stay on the result screen, no celebration.
    expect(find.byType(LevelCompletionScreen), findsNothing);
  });

  testWidgets('a failed attempt never asks the server about completion',
      (tester) async {
    final catalog = _FakeCatalogRepository();

    await _pumpResultScreen(
      tester,
      catalog: catalog,
      result: _result(passed: false),
    );

    expect(catalog.progressCalls, 0);
  });

  testWidgets('no level id means no completion call', (tester) async {
    final catalog = _FakeCatalogRepository();

    await _pumpResultScreen(
      tester,
      catalog: catalog,
      result: _result(passed: true),
      levelId: null,
    );

    expect(catalog.progressCalls, 0);
  });

  testWidgets('a completed level opens the celebration with completed_at',
      (tester) async {
    final catalog = _FakeCatalogRepository(
      progress: LevelProgressDto(
        status: LevelProgressStatus.completed,
        startedAt: DateTime.utc(2026, 11, 1, 9, 15),
        completedAt: DateTime.utc(2026, 11, 12, 17, 40),
        releaseVersion: 1,
      ),
    );

    await _pumpResultScreen(
      tester,
      catalog: catalog,
      result: _result(passed: true),
    );

    expect(find.byType(LevelCompletionScreen), findsOneWidget);
    expect(find.byKey(const Key('level-completed-at')), findsOneWidget);
    expect(find.text('Congratulations!'), findsOneWidget);
  });

  testWidgets('the celebration offers no certificate, email or restart action',
      (tester) async {
    final catalog = _FakeCatalogRepository(
      progress: LevelProgressDto(
        status: LevelProgressStatus.completed,
        startedAt: DateTime.utc(2026, 11, 1, 9, 15),
        completedAt: DateTime.utc(2026, 11, 12, 17, 40),
        releaseVersion: 1,
      ),
    );

    await _pumpResultScreen(
      tester,
      catalog: catalog,
      result: _result(passed: true),
    );

    expect(find.byType(LevelCompletionScreen), findsOneWidget);

    // The handoff forbids all of these: the app owns none of them.
    for (final forbidden in const [
      'Certificate',
      'certificate',
      'Download',
      'download',
      'Resend',
      'resend',
      'Restart',
      'restart',
      'Retake',
    ]) {
      expect(
        find.textContaining(forbidden),
        findsNothing,
        reason: '"$forbidden" must not appear on the completion screen',
      );
    }

    // The only action is going back to learning.
    expect(find.byKey(const Key('level-completed-continue')), findsOneWidget);
  });
}
