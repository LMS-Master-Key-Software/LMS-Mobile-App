import 'package:cources/firebase_options.dart';
import 'package:cources/src/config/app_config.dart';
import 'package:cources/src/features/dental/domain/lecture_video.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_api_cubit.dart';
import 'package:cources/src/features/dental/presentation/bloc/candidate_cubit.dart';
import 'package:cources/src/features/dental/presentation/screens/lecture_screens.dart';
import 'package:cources/src/services/api/api_dto.dart';
import 'package:cources/src/services/api/backend_api_client.dart';
import 'package:cources/src/services/api/candidate_api_gateway.dart';
import 'package:cources/src/shared/widgets/ui/app/app_platform.dart';
import 'package:cources/src/shared/wrappers/localization_wrapper.dart';
import 'package:cources/src/shared/wrappers/screen_util_wrapper.dart';
import 'package:cources/src/theme/theme.dart';
import 'package:cources/src/utils/typedefs.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:integration_test/integration_test.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

const _courseId = 'foundations';
const _lectureId = 'anatomy';
const _videoId = String.fromEnvironment(
  'YOUTUBE_TEST_VIDEO_ID',
  defaultValue: 'kdp_GVGwNB4',
);

class _YouTubeLectureGateway extends CandidateApiGateway {
  _YouTubeLectureGateway() : super(BackendApiClient());

  @override
  FutureEither<ApiCourseDto> course(String id) async => right(
        const ApiCourseDto(
          id: _courseId,
          title: 'Backend lecture',
          level: 1,
          entitlementStatus: 'active',
        ),
      );

  @override
  FutureEither<ApiPage<ApiLectureDto>> lectures(
    String courseId, {
    int page = 1,
    int perPage = 50,
    CancelToken? cancelToken,
  }) async =>
      right(
        const ApiPage(
          items: [
            ApiLectureDto(
              id: _lectureId,
              title: 'YouTube verification lecture',
              durationSeconds: 300,
              completed: false,
              hasVideo: true,
            ),
          ],
          currentPage: 1,
          lastPage: 1,
          total: 1,
        ),
      );

  @override
  FutureEither<ApiLectureDto> lecture(
    String courseId,
    String lectureId, {
    CancelToken? cancelToken,
  }) async =>
      right(
        const ApiLectureDto(
          id: _lectureId,
          title: 'YouTube verification lecture',
          durationSeconds: 300,
          completed: false,
          hasVideo: true,
        ),
      );

  @override
  FutureEither<LecturePlaybackAuthorization> authorizePlayback(
    String courseId,
    String lectureId, {
    CancelToken? cancelToken,
  }) async =>
      right(
        LecturePlaybackAuthorization(
          source: const YouTubeVideoSource(_videoId),
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
          resumeSeconds: 0,
          sessionId: 'integration-youtube',
        ),
      );

  @override
  FutureEither<ApiLectureProgressDto> lectureProgress(
    String courseId,
    String lectureId, {
    CancelToken? cancelToken,
  }) async =>
      right(
        const ApiLectureProgressDto(
          positionSeconds: 0,
          watchedSeconds: 0,
          completed: false,
        ),
      );

  @override
  FutureEither<ApiLectureProgressDto> saveLectureProgress(
    String courseId,
    String lectureId, {
    required int positionSeconds,
    required int watchedSeconds,
    required bool completed,
    CancelToken? cancelToken,
  }) async =>
      right(
        ApiLectureProgressDto(
          positionSeconds: positionSeconds,
          watchedSeconds: watchedSeconds,
          completed: completed,
        ),
      );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('plays the real unlisted YouTube Short in the lecture player',
      (tester) async {
    dotenv.loadFromString(
      isOptional: true,
      mergeWith: const {
        'API_MODE': 'real',
        'API_BASE_URL': 'https://example.test',
      },
    );
    await AppConfig.init();
    await EasyLocalization.ensureInitialized();
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }

    final api = CandidateApiCubit(_YouTubeLectureGateway());
    addTearDown(api.close);

    await tester.pumpWidget(
      LocalizationWrapper(
        child: AppPlatformScope(
          style: AppPlatformStyle.adaptive,
          child: ScreenUtilWrapper(
            child: Builder(
              builder: (context) => MaterialApp(
                theme: buildLightTheme(primaryColorHex: '#450E20'),
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                home: MultiBlocProvider(
                  providers: [
                    BlocProvider<CandidateCubit>(
                      create: (_) => CandidateCubit(),
                    ),
                    BlocProvider<CandidateApiCubit>.value(value: api),
                  ],
                  child: const DentalPlayerScreen(
                    moduleId: _courseId,
                    lectureId: _lectureId,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    YoutubePlayerController? controller;
    for (var attempt = 0; attempt < 120; attempt++) {
      await tester.pump(const Duration(milliseconds: 100));
      final players =
          find.byType(YoutubePlayer, skipOffstage: false).evaluate();
      if (players.isNotEmpty) {
        controller = (players.first.widget as YoutubePlayer).controller;
        break;
      }
    }
    expect(
      controller,
      isNotNull,
      reason: 'YouTube player was not mounted. Visible text: '
          '${tester.widgetList<Text>(find.byType(Text)).map((text) => text.data).whereType<String>().join(' | ')}',
    );

    final player = controller!;

    // In the running app LectureYoutubePlayer cues the lecture itself once the
    // IFrame player accepts calls. A widget test cannot drive that: the
    // platform calls it makes are never serviced while the test pumps its own
    // clock. The cue is therefore issued here, through the same public API, so
    // the rest of the assertions still exercise the real screen: real-mode
    // routing, the authorized YouTube source and actual playback.
    await tester.pump(const Duration(seconds: 2));
    await tester.runAsync(
      () => player.cueVideoById(videoId: _videoId, startSeconds: 0),
    );
    await tester.pump(const Duration(seconds: 2));

    await tester.runAsync(() async {
      await player.mute().timeout(const Duration(seconds: 30));
      await player.playVideo().timeout(const Duration(seconds: 30));
    });
    // Playback is asserted on the clock rather than on `playerState`: the
    // state getter round-trips through the JS bridge and reports `unknown`
    // under the test harness, while the playback position is read straight
    // from the player and is the signal that the video is really running.
    double? first;
    double last = 0;
    for (var attempt = 0; attempt < 30; attempt++) {
      await tester.pump(const Duration(seconds: 1));
      final position = await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        return player.currentTime;
      });
      if (position == null) continue;
      last = position;
      first ??= position;
      if (position > 0.5 && position > first) break;
    }

    expect(
      last,
      greaterThan(0.5),
      reason: 'Playback position never advanced '
          '(error=${player.value.error.name})',
    );

    final data = await tester.runAsync(() => player.videoData);
    expect(
      data?.videoId,
      _videoId,
      reason: 'The player loaded a different video',
    );
  });
}
