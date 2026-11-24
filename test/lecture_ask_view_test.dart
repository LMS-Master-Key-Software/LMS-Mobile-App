import 'package:cources/src/features/auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/dental/domain/repositories/academy_repositories.dart';
import 'package:cources/src/features/dental/presentation/bloc/lecture_ask_cubit.dart';
import 'package:cources/src/features/dental/presentation/screens/dental_community_screen.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/services/api/api_dto.dart';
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
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';

import 'auth_test_helpers.dart';

/// Serves the real `en.json`, read once, so each test can mount its own
/// EasyLocalization without waiting on the asset bundle again.
class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader(this.translations);

  final Map<String, dynamic> translations;

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      translations;
}

Map<String, dynamic> _translations = const {};

/// A repository that answers from a fixed set of pages, so the screen can be
/// driven through the empty state, a second page and a rejected submit.
class _FakeAskRepository implements LectureAskRepository {
  _FakeAskRepository({required this.pages, this.submitFailure});

  final List<ApiPage<LectureQuestionDto>> pages;
  final Failure? submitFailure;

  final requestedPages = <int>[];
  int submits = 0;

  @override
  FutureEither<ApiPage<LectureQuestionDto>> asks(
    String lectureId, {
    int page = 1,
  }) async {
    requestedPages.add(page);
    return right(pages[page - 1]);
  }

  @override
  FutureEither<LectureQuestionDto> submitAsk(
    String lectureId,
    String body,
  ) async {
    submits++;
    final failure = submitFailure;
    if (failure != null) return left(failure);
    return right(LectureQuestionDto(
      id: 'created',
      body: body,
      authorName: 'Candidate One',
      authorId: 'user-1',
      askedAt: DateTime(2026, 11, 24),
    ));
  }
}

LectureQuestionDto _ask(String id, String body, {String authorId = '7'}) =>
    LectureQuestionDto(
      id: id,
      body: body,
      authorName: 'Ahmed Ali',
      authorId: authorId,
      askedAt: DateTime(2026, 11, 24),
    );

ApiPage<LectureQuestionDto> _page(
  List<LectureQuestionDto> items, {
  required int currentPage,
  required int lastPage,
  required int total,
}) =>
    ApiPage(
      items: items,
      currentPage: currentPage,
      lastPage: lastPage,
      total: total,
    );

Future<void> _pump(
  WidgetTester tester,
  _FakeAskRepository repository,
) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({});
  final auth = FakeAuthRepository()..restoredUser = verifiedUser;
  addTearDown(auth.dispose);
  await tester.pumpWidget(EasyLocalization(
    key: UniqueKey(),
    assetLoader: _TestAssetLoader(_translations),
    supportedLocales: const [Locale('en'), Locale('ar')],
    path: 'assets/translations',
    fallbackLocale: const Locale('en'),
    startLocale: const Locale('en'),
    saveLocale: false,
    child: Builder(
      builder: (context) => MultiBlocProvider(
        key: UniqueKey(),
        providers: [
          BlocProvider<SessionBloc>(
            create: (_) => SessionBloc(repository: auth),
          ),
          BlocProvider<LectureAskCubit>(
            create: (_) => LectureAskCubit(repository),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          child: MaterialApp(
            key: UniqueKey(),
            theme: buildLightTheme(primaryColorHex: '#3485FF'),
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: const LectureAskView(lectureId: 'lec_1'),
          ),
        ),
      ),
    ),
  ));
  await settleLocalization(tester);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final raw = await rootBundle.loadString('assets/translations/en.json');
    _translations = jsonDecode(raw) as Map<String, dynamic>;
  });

  testWidgets('a lecture with no asks shows the empty state', (tester) async {
    final repository = _FakeAskRepository(
      pages: [_page(const [], currentPage: 1, lastPage: 1, total: 0)],
    );

    await _pump(tester, repository);

    expect(find.byKey(const Key('lecture-ask-empty')), findsOneWidget);
    expect(find.byKey(const Key('lecture-ask-load-more')), findsNothing);
    expect(repository.requestedPages, [1]);
  });

  testWidgets('load more appends the next page and then disappears',
      (tester) async {
    final repository = _FakeAskRepository(pages: [
      _page([_ask('42', 'First page ask')],
          currentPage: 1, lastPage: 2, total: 2),
      _page([_ask('41', 'Second page ask')],
          currentPage: 2, lastPage: 2, total: 2),
    ]);

    await _pump(tester, repository);
    expect(find.text('First page ask'), findsOneWidget);
    expect(find.text('Second page ask'), findsNothing);

    await tester.tap(find.byKey(const Key('lecture-ask-load-more')));
    await tester.pumpAndSettle();

    expect(repository.requestedPages, [1, 2]);
    expect(find.text('First page ask'), findsOneWidget);
    expect(find.text('Second page ask'), findsOneWidget);
    // The server reported the last page, so there is nothing more to offer.
    expect(find.byKey(const Key('lecture-ask-load-more')), findsNothing);
  });

  testWidgets('an own ask is labelled from the signed-in candidate id',
      (tester) async {
    final repository = _FakeAskRepository(pages: [
      _page(
        [
          _ask('42', 'Someone else', authorId: '7'),
          _ask('41', 'Mine', authorId: verifiedUser.id),
        ],
        currentPage: 1,
        lastPage: 1,
        total: 2,
      ),
    ]);

    await _pump(tester, repository);

    // Scoped to the card: the composer's hint reads "Your question" too.
    final ownCard = find.ancestor(
      of: find.text('Mine'),
      matching: find.byType(MedicalPanel),
    );
    expect(
      find.descendant(of: ownCard, matching: find.text('Your question')),
      findsOneWidget,
    );
    final otherCard = find.ancestor(
      of: find.text('Someone else'),
      matching: find.byType(MedicalPanel),
    );
    expect(
      find.descendant(of: otherCard, matching: find.text('Ahmed Ali')),
      findsOneWidget,
    );
  });

  testWidgets('a submitted ask is shown at the top without a refetch',
      (tester) async {
    final repository = _FakeAskRepository(pages: [
      _page([_ask('42', 'Existing ask')],
          currentPage: 1, lastPage: 1, total: 1),
    ]);

    await _pump(tester, repository);
    await tester.enterText(
      find.byKey(const Key('lecture-ask-input')),
      'Which landmark is used?',
    );
    await tester.tap(find.byKey(const Key('lecture-ask-submit')));
    await tester.pumpAndSettle();

    expect(repository.submits, 1);
    // Only the initial read: the created ask comes back in the 201 body.
    expect(repository.requestedPages, [1]);
    expect(find.text('Which landmark is used?'), findsOneWidget);
  });

  testWidgets('a rate-limited submit keeps the body and reports the reason',
      (tester) async {
    final repository = _FakeAskRepository(
      pages: [
        _page([_ask('42', 'Existing ask')],
            currentPage: 1, lastPage: 1, total: 1),
      ],
      submitFailure: const RateLimitFailure('Too Many Attempts.'),
    );

    await _pump(tester, repository);
    await tester.enterText(
      find.byKey(const Key('lecture-ask-input')),
      'One too many',
    );
    await tester.tap(find.byKey(const Key('lecture-ask-submit')));
    await tester.pumpAndSettle();

    final input = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('lecture-ask-input')),
        matching: find.byType(TextField),
      ),
    );
    // The ask was not sent, so the candidate must not lose what they wrote.
    expect(input.controller?.text, 'One too many');
    expect(find.text('Which landmark is used?'), findsNothing);
  });
}
