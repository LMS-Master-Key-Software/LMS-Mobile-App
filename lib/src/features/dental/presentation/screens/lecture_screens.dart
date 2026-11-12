import 'dart:async';
import 'package:cources/src/imports/imports.dart';
import '../../../auth/presentation/providers/session_bloc.dart';
import 'package:cources/src/features/learning/presentation/widgets/medical_ui.dart';
import '../../../../config/delivered_features.dart';
import '../../../../services/api/api_dto.dart';
import '../../domain/dental_catalog.dart';
import '../bloc/candidate_cubit.dart';
import '../bloc/candidate_api_cubit.dart';
import '../widgets/dental_access_gate.dart';
import '../../../../services/api/api_runtime.dart';
import 'package:video_player/video_player.dart';
import '../../../../services/protected_content_service.dart';
import '../../../../services/fullscreen_presentation_service.dart';
import '../../domain/lecture_progress_coordinator.dart';
import '../../data/datasources/secure_lecture_progress_store.dart';
import '../../domain/lecture_video.dart';
import '../widgets/lecture_youtube_player.dart';
import '../youtube_iframe_controller.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

/// Product decision: lecture watch progress is postponed for this release.
const bool lectureProgressTrackingEnabled = false;

class DentalLectureScreen extends StatelessWidget {
  const DentalLectureScreen(
      {super.key, required this.moduleId, required this.lectureId});
  final String moduleId;
  final String lectureId;
  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteDentalLecture(moduleId: moduleId, lectureId: lectureId);
    }
    final module = DentalCatalog.module(moduleId);
    final lecture = DentalCatalog.lecture(moduleId, lectureId);
    if (module == null || lecture == null) {
      return MedicalScreen(
          title: 'dental.lecture'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final state = context.watch<CandidateCubit>().state;
    return DentalAccessGate(
        level: module.level,
        courseId: module.id,
        child: MedicalScreen(title: lecture.title, children: [
          MedicalPanel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                MedicalHeading(lecture.title),
                SizedBox(height: AppSpacing.sm),
                Text(lecture.summary),
                Text('${lecture.minutes} ${'mvp.minutes'.tr()}'),
                Text(state.completed.contains(lecture.id)
                    ? 'dental.completed'.tr()
                    : 'dental.notWatched'.tr()),
              ])),
          AppButton(
              label: 'dental.openPlayer'.tr(),
              onPressed: () => context.pushNamed('dentalPlayer',
                  pathParameters: {'module': moduleId, 'lecture': lectureId})),
          AppButton(
              label: 'dental.lectureQuiz'.tr(),
              variant: ButtonVariant.outline,
              onPressed: () => context.pushNamed('dentalQuiz',
                  pathParameters: {'module': moduleId, 'lecture': lectureId})),
          AppButton(
              label: 'dental.lectureAsk'.tr(),
              variant: ButtonVariant.outline,
              onPressed: () => context.pushNamed('dentalAsk',
                  pathParameters: {'module': moduleId, 'lecture': lectureId})),
          MedicalPanel(
              child: AppListTile(
                  title: 'dental.resources'.tr(),
                  subtitle: 'dental.noLectureResources'.tr(),
                  leading: const Icon(Icons.folder_outlined))),
        ]));
  }
}

enum DemoPlayerMode {
  loading,
  ready,
  processing,
  connectionError,
  expired,
  unavailable,
  playbackError
}

class DentalPlayerScreen extends StatefulWidget {
  const DentalPlayerScreen(
      {super.key,
      required this.moduleId,
      required this.lectureId,
      this.fullscreen = false});
  final String moduleId;
  final String lectureId;
  final bool fullscreen;
  @override
  State<DentalPlayerScreen> createState() => _DentalPlayerScreenState();
}

class _DentalPlayerScreenState extends State<DentalPlayerScreen>
    with WidgetsBindingObserver {
  Timer? timer;
  late int seconds;
  bool playing = false;
  bool resumePrompt = false;
  DemoPlayerMode mode = DemoPlayerMode.ready;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    seconds =
        context.read<CandidateCubit>().state.positions[widget.lectureId] ?? 0;
    resumePrompt = seconds > 0;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && playing) {
      timer?.cancel();
      if (mounted) setState(() => playing = false);
    }
  }

  Future<void> _openFullscreen() async {
    timer?.cancel();
    setState(() => playing = false);
    await context.pushNamed('dentalPlayerFullscreen', pathParameters: {
      'module': widget.moduleId,
      'lecture': widget.lectureId,
    });
    if (!mounted) return;
    setState(() {
      seconds =
          context.read<CandidateCubit>().state.positions[widget.lectureId] ??
              seconds;
      resumePrompt = false;
    });
  }

  void _toggle(int total) {
    if (playing) {
      timer?.cancel();
      setState(() => playing = false);
      return;
    }
    setState(() {
      playing = true;
      resumePrompt = false;
    });
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final module = DentalCatalog.module(widget.moduleId);
      if (module == null ||
          !context.read<CandidateCubit>().state.canAccessCourse(module)) {
        timer?.cancel();
        setState(() => playing = false);
        return;
      }
      if (seconds >= total) {
        timer?.cancel();
        setState(() => playing = false);
        return;
      }
      setState(() => seconds++);
      context.read<CandidateCubit>().savePosition(widget.lectureId, seconds);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (AppConfig.apiRuntime.mode == ApiRuntimeMode.real) {
      return _RemoteDentalPlayer(
          key: ValueKey('${widget.moduleId}/${widget.lectureId}'),
          courseId: widget.moduleId,
          lectureId: widget.lectureId,
          fullscreen: widget.fullscreen);
    }
    final module = DentalCatalog.module(widget.moduleId);
    final lecture = DentalCatalog.lecture(widget.moduleId, widget.lectureId);
    if (module == null || lecture == null) {
      return MedicalScreen(
          title: 'dental.player'.tr(),
          children: [Text('mvp.unavailable'.tr())]);
    }
    final total = lecture.minutes * 60;
    return DentalAccessGate(
        level: module.level,
        courseId: module.id,
        child: MedicalScreen(
            title: widget.fullscreen
                ? 'dental.fullscreen'.tr()
                : 'dental.player'.tr(),
            children: [
              Container(
                  height: widget.fullscreen
                      ? AppSpacing.xxxl * 5
                      : AppSpacing.xxxl * 3,
                  decoration: BoxDecoration(
                      color: context.colors.primaryContainer,
                      borderRadius: AppBorders.card),
                  child: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.play_circle_outline,
                        size: AppSpacing.xxxl, color: context.colors.primary),
                    Text('dental.simulatedPlayback'.tr(),
                        textAlign: TextAlign.center),
                  ]))),
              Text(lecture.title, style: context.textTheme.titleLarge),
              Text('dental.noStreaming'.tr(),
                  style: context.textTheme.bodySmall),
              TextButton(
                  onPressed: () => context.pushNamed('contentProtection'),
                  child: Text('dental.protectedContent'.tr())),
              if (resumePrompt)
                MedicalPanel(
                    child: Column(children: [
                  Text('dental.resumePrompt'.tr()),
                  AppButton(
                      label: 'dental.resume'.tr(),
                      onPressed: () => _toggle(total)),
                  TextButton(
                      onPressed: () {
                        setState(() {
                          seconds = 0;
                          resumePrompt = false;
                        });
                        context
                            .read<CandidateCubit>()
                            .savePosition(widget.lectureId, 0);
                      },
                      child: Text('dental.startOver'.tr())),
                ])),
              if (mode == DemoPlayerMode.ready) ...[
                Slider(
                    value: seconds.clamp(0, total).toDouble(),
                    min: 0,
                    max: total.toDouble(),
                    onChanged: (value) {
                      setState(() => seconds = value.round());
                      context
                          .read<CandidateCubit>()
                          .savePosition(widget.lectureId, seconds);
                    }),
                Text('${_time(seconds)} / ${_time(total)}'),
                Row(children: [
                  IconButton(
                      tooltip: 'dental.seekBack'.tr(),
                      onPressed: () => _seek(-10, total),
                      icon: const Icon(Icons.replay_10)),
                  Expanded(
                      child: AppButton(
                          label: playing
                              ? 'dental.pause'.tr()
                              : 'dental.play'.tr(),
                          onPressed: () => _toggle(total))),
                  IconButton(
                      tooltip: 'dental.seekForward'.tr(),
                      onPressed: () => _seek(10, total),
                      icon: const Icon(Icons.forward_10)),
                ]),
                AppButton(
                    label: widget.fullscreen
                        ? 'dental.exitFullscreen'.tr()
                        : 'dental.fullscreen'.tr(),
                    variant: ButtonVariant.outline,
                    onPressed: widget.fullscreen
                        ? () => context.pop()
                        : _openFullscreen),
                AppButton(
                    label: 'dental.markCompleted'.tr(),
                    onPressed: () => context
                        .read<CandidateCubit>()
                        .completeLecture(widget.lectureId)),
                if (context
                    .watch<CandidateCubit>()
                    .state
                    .completed
                    .contains(widget.lectureId))
                  Text('dental.completed'.tr()),
              ] else
                MedicalEmpty(
                    icon: mode == DemoPlayerMode.loading
                        ? Icons.hourglass_top_outlined
                        : Icons.error_outline,
                    title: (mode == DemoPlayerMode.loading
                            ? 'dental.loadingVideo'
                            : 'dental.playbackUnavailable')
                        .tr(),
                    message: switch (mode) {
                      DemoPlayerMode.loading => 'dental.loadingVideo'.tr(),
                      DemoPlayerMode.processing => 'dental.processing'.tr(),
                      DemoPlayerMode.connectionError =>
                        'dental.connectionError'.tr(),
                      DemoPlayerMode.expired => 'dental.accessExpired'.tr(),
                      DemoPlayerMode.unavailable =>
                        'dental.videoUnavailable'.tr(),
                      DemoPlayerMode.playbackError =>
                        'dental.playbackError'.tr(),
                      _ => ''
                    },
                    action: AppButton(
                        label: 'dental.retry'.tr(),
                        onPressed: () =>
                            setState(() => mode = DemoPlayerMode.ready))),
              if (kDebugMode)
                Wrap(spacing: AppSpacing.sm, children: [
                  for (final value in DemoPlayerMode.values)
                    TextButton(
                        onPressed: () {
                          timer?.cancel();
                          setState(() {
                            mode = value;
                            playing = false;
                          });
                        },
                        child: Text(value.name)),
                ]),
              AppButton(
                  label: 'dental.previousLecture'.tr(),
                  variant: ButtonVariant.outline,
                  onPressed: () {
                    final index = module.lectures
                        .indexWhere((item) => item.id == widget.lectureId);
                    if (index > 0) {
                      context.pushNamed('dentalLecture', pathParameters: {
                        'module': widget.moduleId,
                        'lecture': module.lectures[index - 1].id
                      });
                    } else {
                      context.pushNamed('dentalModule',
                          pathParameters: {'id': module.id});
                    }
                  }),
              AppButton(
                  label: 'dental.nextLecture'.tr(),
                  variant: ButtonVariant.outline,
                  onPressed: () {
                    final index = module.lectures
                        .indexWhere((item) => item.id == widget.lectureId);
                    if (index + 1 < module.lectures.length) {
                      context.pushNamed('dentalLecture', pathParameters: {
                        'module': widget.moduleId,
                        'lecture': module.lectures[index + 1].id
                      });
                    } else {
                      context.pushNamed('dentalModule',
                          pathParameters: {'id': module.id});
                    }
                  }),
            ]));
  }

  void _seek(int offset, int total) {
    setState(() => seconds = (seconds + offset).clamp(0, total));
    context.read<CandidateCubit>().savePosition(widget.lectureId, seconds);
  }

  String _time(int value) =>
      '${value ~/ 60}:${(value % 60).toString().padLeft(2, '0')}';
}

class _RemoteDentalLecture extends StatefulWidget {
  const _RemoteDentalLecture({required this.moduleId, required this.lectureId});
  final String moduleId;
  final String lectureId;

  @override
  State<_RemoteDentalLecture> createState() => _RemoteDentalLectureState();
}

class _RemoteDentalLectureState extends State<_RemoteDentalLecture> {
  @override
  void initState() {
    super.initState();
    unawaited(ProtectedContentService.acquire());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context
            .read<CandidateApiCubit>()
            .loadLecture(widget.moduleId, widget.lectureId);
      }
    });
  }

  @override
  void dispose() {
    unawaited(ProtectedContentService.release());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final request = context.watch<CandidateApiCubit>().state.lectureDetails[
        CandidateApiCubit.lectureKey(widget.moduleId, widget.lectureId)];
    return MedicalScreen(title: 'dental.lecture'.tr(), children: [
      switch (request) {
        null ||
        RequestInitial() ||
        RequestLoading() =>
          const MedicalListSkeleton(items: 3),
        RequestFailure(:final failure) => _RemoteLectureError(
            failure: failure,
            retry: () => context
                .read<CandidateApiCubit>()
                .loadLecture(widget.moduleId, widget.lectureId),
          ),
        RequestSuccess(:final data) => Column(children: [
            MedicalPanel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  MedicalHeading(data.title),
                  Text(
                      '${(data.durationSeconds / 60).ceil()} ${'mvp.minutes'.tr()}'),
                ])),
            AppButton(
                label: 'dental.openPlayer'.tr(),
                onPressed: data.hasVideo == false
                    ? null
                    : () => context.pushNamed('dentalPlayer', pathParameters: {
                          'module': widget.moduleId,
                          'lecture': data.id,
                        })),
            if (data.hasVideo == false)
              MedicalEmpty(
                  icon: Icons.videocam_off_outlined,
                  title: 'dental.videoUnavailable'.tr(),
                  message: 'dental.noVideoAttached'.tr()),
            if (data.hasQuiz ?? false)
              AppButton(
                  label: 'dental.lectureQuiz'.tr(),
                  variant: ButtonVariant.outline,
                  onPressed: () => data.quizAssessmentId == null
                      ? context.pushNamed('dentalQuiz', pathParameters: {
                          'module': widget.moduleId,
                          'lecture': data.id,
                        })
                      : context
                          .pushNamed('candidateAssessment', pathParameters: {
                          'assessment': data.quizAssessmentId!,
                        })),
            AppButton(
                label: 'dental.lectureAsk'.tr(),
                variant: ButtonVariant.outline,
                onPressed: () =>
                    context.pushNamed('dentalAsk', pathParameters: {
                      'module': widget.moduleId,
                      'lecture': data.id,
                    })),
            AppButton(
                label: 'dental.attachments'.tr(),
                variant: ButtonVariant.outline,
                onPressed: () =>
                    context.pushNamed('lectureAttachments', pathParameters: {
                      'module': widget.moduleId,
                      'lecture': data.id,
                    })),
            // Comments are not delivered by the API yet; the mock-backed
            // screen stays reachable in debug only.
            if (DeliveredFeatures.undeliveredVisible)
              AppButton(
                  label: 'dental.comments'.tr(),
                  variant: ButtonVariant.outline,
                  onPressed: () =>
                      context.pushNamed('lectureComments', pathParameters: {
                        'module': widget.moduleId,
                        'lecture': data.id,
                      })),
          ]),
      },
    ]);
  }
}

class _RemoteLectureError extends StatelessWidget {
  const _RemoteLectureError({required this.failure, required this.retry});
  final Failure failure;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => MedicalEmpty(
        icon: failure is ForbiddenFailure
            ? Icons.lock_outline
            : Icons.cloud_off_outlined,
        title: failure is ForbiddenFailure
            ? 'status.forbidden'.tr()
            : 'status.server'.tr(),
        message: switch (failure) {
          UnauthorizedFailure() => 'dental.sessionExpired'.tr(),
          ForbiddenFailure() => 'dental.courseAccessInactive'.tr(),
          NotFoundFailure() => 'dental.lectureUnavailable'.tr(),
          AccessExpiredFailure() => 'dental.accessExpired'.tr(),
          NetworkFailure() || TimeoutFailure() => 'dental.connectionError'.tr(),
          _ => 'dental.playbackError'.tr(),
        },
        action: AppButton(label: 'status.retry'.tr(), onPressed: retry),
      );
}

class _RemoteDentalPlayer extends StatefulWidget {
  const _RemoteDentalPlayer({
    super.key,
    required this.courseId,
    required this.lectureId,
    required this.fullscreen,
  });
  final String courseId;
  final String lectureId;
  final bool fullscreen;

  @override
  State<_RemoteDentalPlayer> createState() => _RemoteDentalPlayerState();
}

class _RemoteDentalPlayerState extends State<_RemoteDentalPlayer>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  YoutubePlayerController? _youtubeController;
  StreamSubscription<YoutubeVideoState>? _youtubePositionSubscription;
  StreamSubscription<YoutubePlayerValue>? _youtubeValueSubscription;
  Timer? _expiryTimer;
  bool _initializing = true;
  bool _expired = false;
  bool _completed = false;
  bool _completionRequested = false;
  bool _authorizing = false;
  bool _openingFullscreen = false;
  bool _screenCaptured = false;
  bool _lifecycleBlocked = false;
  bool _networkAvailable = true;
  bool _disposed = false;
  bool _fullscreenLeaseAcquired = false;
  bool _missingVideo = false;
  int _youtubeResumeSeconds = 0;
  VoidCallback? _controllerListener;
  double? _doubleTapX;
  int _lastPositionSeconds = 0;
  int _watchedSeconds = 0;
  Future<void> _screenConfiguration = Future<void>.value();
  Future<void> _protectionSetup = Future<void>.value();
  Failure? _playerFailure;
  Failure? _progressFailure;
  late final CandidateApiCubit _api;
  late final String? _accountId;
  late final LectureProgressCoordinator _progressCoordinator;
  final InternetConnection _connection = InternetConnection();
  CancelToken? _authorizationCancel;
  CancelToken? _lecturesCancel;
  CancelToken? _lectureCancel;
  CancelToken? _progressReadCancel;
  StreamSubscription<bool>? _captureSubscription;
  StreamSubscription<InternetStatus>? _networkSubscription;

  String get _key =>
      CandidateApiCubit.lectureKey(widget.courseId, widget.lectureId);

  /// Signed-in account id, from the Laravel session.
  String? _currentAccountId() {
    if (!mounted) return _accountId;
    return context.read<SessionBloc>().state.userOrNull?.id;
  }

  @override
  void initState() {
    super.initState();
    _api = context.read<CandidateApiCubit>();
    _accountId = context.read<SessionBloc>().state.userOrNull?.id;
    _progressCoordinator = LectureProgressCoordinator(
      persist: _persistProgressToServer,
      onError: (error, stackTrace) {
        AppLogger.warning(
          'Lecture progress synchronization failed',
          error: error,
          stackTrace: stackTrace,
          category: LogCategory.backend,
        );
        if (mounted) {
          setState(() {
            _progressFailure = Failure.fromException(error, stackTrace);
          });
        }
      },
      pendingStore:
          _accountId == null ? null : const SecureLectureProgressStore(),
      accountId: _accountId,
      courseId: widget.courseId,
      lectureId: widget.lectureId,
    );
    _protectionSetup = ProtectedContentService.acquire();
    unawaited(_api.loadCourse(widget.courseId));
    _networkSubscription = _connection.onStatusChange.listen(
      _onNetworkStatusChanged,
      onError: (Object error, StackTrace stackTrace) {
        AppLogger.warning(
          'Playback connectivity monitoring failed',
          error: error,
          stackTrace: stackTrace,
          category: LogCategory.backend,
        );
      },
    );
    unawaited(_checkNetwork());
    _lecturesCancel = CancelToken();
    unawaited(_api.loadLectures(widget.courseId, cancelToken: _lecturesCancel));
    // Fullscreen system presentation is applied per source: the HLS route uses
    // FullscreenPresentationService, YouTube uses its own overlay fullscreen.
    if (ProtectedContentService.supportsCaptureMonitoring) {
      _captureSubscription = ProtectedContentService.captureState.listen(
          _onCaptureChanged, onError: (Object error, StackTrace stackTrace) {
        AppLogger.warning(
          'iOS screen-capture monitoring failed',
          error: error,
          stackTrace: stackTrace,
          category: LogCategory.app,
        );
      });
    }
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _screenConfiguration;
      await _protectionSetup;
      if (mounted) await _authorize();
    });
  }

  @override
  void didUpdateWidget(covariant _RemoteDentalPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A YouTube lecture owns its own fullscreen presentation, so the HLS
    // route service must not also drive SystemChrome for it.
    if (oldWidget.fullscreen != widget.fullscreen &&
        _youtubeController == null) {
      _screenConfiguration = widget.fullscreen
          ? _configureFullscreen()
          : _restoreFullscreenConfiguration();
    }
  }

  Future<void> _checkNetwork() async {
    try {
      _setNetworkAvailable(await _connection.hasInternetAccess);
    } catch (error, stackTrace) {
      AppLogger.warning(
        'Initial playback connectivity check failed',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.backend,
      );
    }
  }

  void _onNetworkStatusChanged(InternetStatus status) {
    _setNetworkAvailable(status == InternetStatus.connected);
  }

  void _setNetworkAvailable(bool available) {
    if (!mounted || available == _networkAvailable) return;
    setState(() => _networkAvailable = available);
    if (!available) {
      final controller = _controller;
      if (controller != null && controller.value.isPlaying) {
        unawaited(controller.pause());
      }
      final youtube = _youtubeController;
      if (youtube != null && youtube.value.playerState == PlayerState.playing) {
        unawaited(youtube.pauseVideo());
      }
      unawaited(_saveProgress(flush: true));
    } else if (_controller != null) {
      unawaited(_saveProgress(flush: true));
      unawaited(_progressCoordinator.flushPending());
    } else if (_youtubeController != null && _playerFailure != null) {
      unawaited(_authorize());
    } else {
      unawaited(_progressCoordinator.flushPending());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final blocked = state != AppLifecycleState.resumed;
    if (mounted && blocked != _lifecycleBlocked) {
      setState(() => _lifecycleBlocked = blocked);
    }
    if (!blocked) {
      if (_accountId != null &&
          _currentAccountId() == _accountId &&
          _networkAvailable) {
        unawaited(_progressCoordinator.flushPending());
      }
      return;
    }
    final controller = _controller;
    if (controller != null && controller.value.isPlaying) {
      controller.pause();
      _saveProgress();
    }
    final youtube = _youtubeController;
    if (youtube != null && youtube.value.playerState == PlayerState.playing) {
      unawaited(youtube.pauseVideo());
      unawaited(_saveProgress());
    }
  }

  void _onCaptureChanged(bool captured) {
    if (!mounted || captured == _screenCaptured) return;
    setState(() => _screenCaptured = captured);
    if (captured) {
      _controller?.pause();
      final youtube = _youtubeController;
      if (youtube != null) unawaited(youtube.pauseVideo());
      unawaited(_saveProgress());
    }
  }

  Future<void> _authorize() async {
    if (!mounted || _authorizing) return;
    _authorizing = true;
    try {
      await _authorizePlayback();
    } finally {
      _authorizing = false;
    }
  }

  Future<void> _authorizePlayback() async {
    if (!mounted) return;
    setState(() {
      _initializing = true;
      _expired = false;
      _completed = false;
      _completionRequested = false;
      _watchedSeconds = 0;
      _playerFailure = null;
      _progressFailure = null;
      _missingVideo = false;
    });
    await _progressCoordinator.restorePending();
    _expiryTimer?.cancel();
    final previous = _controller;
    _controller = null;
    if (previous != null) {
      _detachControllerListener(previous);
      await _disposeController(previous);
    }
    await _disposeYoutubePlayer();
    if (!mounted) return;
    _lectureCancel?.cancel('Lecture metadata request superseded');
    final lectureCancel = CancelToken();
    _lectureCancel = lectureCancel;
    await _api.loadLecture(widget.courseId, widget.lectureId,
        cancelToken: lectureCancel);
    if (!mounted || lectureCancel.isCancelled) return;
    final lectureRequest = _api.state.lectureDetails[_key];
    if (lectureRequest case RequestFailure(:final failure)) {
      setState(() {
        _playerFailure = failure;
        _initializing = false;
      });
      return;
    }
    if (lectureRequest case RequestSuccess(:final data)
        when data.hasVideo == false) {
      setState(() {
        _missingVideo = true;
        _initializing = false;
      });
      return;
    }
    _authorizationCancel?.cancel('Playback authorization superseded');
    final authorizationCancel = CancelToken();
    _authorizationCancel = authorizationCancel;
    await _api.authorizePlayback(widget.courseId, widget.lectureId,
        cancelToken: authorizationCancel);
    if (!mounted || authorizationCancel.isCancelled) return;
    final request = _api.state.playback[_key];
    if (request case RequestFailure(:final failure)) {
      setState(() {
        _playerFailure = failure;
        _initializing = false;
      });
      return;
    }
    if (request is! RequestSuccess<LecturePlaybackAuthorization>) {
      setState(() {
        _playerFailure =
            const ServerFailure('Playback authorization is unavailable.');
        _initializing = false;
      });
      return;
    }
    final authorization = request.data;
    if (!authorization.expiresAt.isAfter(DateTime.now())) {
      setState(() {
        _expired = true;
        _initializing = false;
      });
      return;
    }
    _progressReadCancel?.cancel('Progress read superseded');
    final progressReadCancel = CancelToken();
    _progressReadCancel = progressReadCancel;
    await _api.loadProgress(widget.courseId, widget.lectureId,
        cancelToken: progressReadCancel);
    if (!mounted || progressReadCancel.isCancelled) return;
    final progress = _api.state.progress[_key];
    var resumeSeconds = authorization.resumeSeconds;
    if (progress case RequestSuccess(:final data)) {
      resumeSeconds = data.positionSeconds;
      _completed = data.completed;
      _watchedSeconds = data.watchedSeconds ?? 0;
      await _progressCoordinator.reconcile(
        serverPositionSeconds: data.positionSeconds,
        serverWatchedSeconds: data.watchedSeconds,
        serverCompleted: data.completed,
        serverUpdatedAt: data.updatedAt,
      );
      final pending = _progressCoordinator.pendingSample;
      if (pending != null && pending.positionSeconds > resumeSeconds) {
        resumeSeconds = pending.positionSeconds;
      }
      if (_progressCoordinator.hasPending && _networkAvailable) {
        unawaited(_progressCoordinator.flushPending());
      }
    } else if (progress case RequestFailure(:final failure)) {
      _progressFailure = failure;
    }
    await _initializeAuthorizedSource(authorization, resumeSeconds);
  }

  Future<void> _initializeAuthorizedSource(
    LecturePlaybackAuthorization authorization,
    int resumeSeconds,
  ) async {
    switch (authorization.source) {
      case ProtectedHlsVideoSource(:final manifestUri):
        await _initializeHls(manifestUri, authorization, resumeSeconds);
      case YouTubeVideoSource(:final videoId):
        await _initializeYouTube(videoId, authorization, resumeSeconds);
      case MockVideoSource():
        if (mounted) {
          setState(() {
            _playerFailure = const BackendUnavailableFailure(
                'Mock playback is unavailable in the authenticated player.');
            _initializing = false;
          });
        }
    }
  }

  Future<void> _initializeHls(
    Uri manifestUri,
    LecturePlaybackAuthorization authorization,
    int resumeSeconds,
  ) async {
    VideoPlayerController? pendingController;
    try {
      final controller = VideoPlayerController.networkUrl(manifestUri);
      pendingController = controller;
      await controller.initialize();
      if (!mounted) {
        await _disposeController(controller);
        return;
      }
      final durationSeconds = controller.value.duration.inSeconds;
      if (resumeSeconds > 0) {
        final safePosition = durationSeconds > 0
            ? resumeSeconds.clamp(0, durationSeconds - 1)
            : resumeSeconds;
        await controller.seekTo(Duration(seconds: safePosition));
      }
      _attachControllerListener(controller);
      setState(() {
        _controller = controller;
        _initializing = false;
      });
      pendingController = null;
      if (widget.fullscreen) _screenConfiguration = _configureFullscreen();
      _lastPositionSeconds = controller.value.position.inSeconds;
      _startExpiryTimer(authorization.expiresAt);
    } catch (_) {
      if (pendingController != null) {
        await _disposeController(pendingController);
      }
      if (mounted) {
        setState(() {
          _playerFailure =
              const NetworkFailure('Unable to initialize lecture playback.');
          _initializing = false;
        });
      }
    }
  }

  Future<void> _initializeYouTube(
    String videoId,
    LecturePlaybackAuthorization authorization,
    int resumeSeconds,
  ) async {
    // Lectures are hosted as unlisted YouTube videos, so an authorized
    // YouTube source is production content. It must not be gated behind the
    // `YOUTUBE_DEMO_ENABLED` debug flag, which is only for the demo screen.
    try {
      final languageCode = context.locale.languageCode == 'ar' ? 'ar' : 'en';
      final controller = createYouTubeIFrameController(
        videoId: videoId,
        languageCode: languageCode,
        startSeconds: resumeSeconds,
      );
      _youtubeController = controller;
      _youtubeResumeSeconds = resumeSeconds;
      _lastPositionSeconds = resumeSeconds;
      _youtubePositionSubscription =
          controller.videoStateStream.listen(_onYoutubePosition);
      _youtubeValueSubscription =
          controller.stream.listen(_onYoutubeValueChanged);
      if (!mounted) {
        await _disposeYoutubePlayer();
        return;
      }
      setState(() => _initializing = false);
      _startExpiryTimer(authorization.expiresAt);
    } on FormatException {
      if (mounted) {
        setState(() {
          _playerFailure = const ValidationFailure(
              'YouTube player configuration is invalid.');
          _initializing = false;
        });
      }
    } catch (_) {
      await _disposeYoutubePlayer();
      if (mounted) {
        setState(() {
          _playerFailure =
              const NetworkFailure('Unable to initialize lecture playback.');
          _initializing = false;
        });
      }
    }
  }

  void _onYoutubePosition(YoutubeVideoState state) {
    if (_disposed || _youtubeController == null) return;
    final positionSeconds = state.position.inSeconds;
    final isPlaying =
        _youtubeController?.value.playerState == PlayerState.playing;
    final delta = positionSeconds - _lastPositionSeconds;
    if (isPlaying && delta > 0 && delta <= 3) {
      _watchedSeconds += delta;
    }
    _lastPositionSeconds = positionSeconds;
    _progressCoordinator.record(
      positionSeconds,
      watchedSeconds: _watchedSeconds,
      flush: !isPlaying,
    );
  }

  void _onYoutubeValueChanged(YoutubePlayerValue value) {
    if (_disposed || !mounted) return;
    if (value.hasError) {
      setState(() {
        _playerFailure = const NetworkFailure('Lecture video is unavailable.');
      });
      unawaited(_youtubeController?.pauseVideo());
      return;
    }
    if (value.playerState == PlayerState.ended && !_completionRequested) {
      final durationSeconds = value.metaData.duration.inSeconds;
      final policy = switch (_api.state.playback[_key]) {
        RequestSuccess(:final data) => data.completionPolicy,
        _ => null,
      };
      final canRequestCompletion = policy != null &&
          durationSeconds > 0 &&
          _watchedSeconds / durationSeconds >= policy.minimumWatchedRatio;
      _completionRequested = canRequestCompletion;
      unawaited(_saveProgress(completed: canRequestCompletion, flush: true));
    }
  }

  void _startExpiryTimer(DateTime expiresAt) {
    _expiryTimer?.cancel();
    final remaining = expiresAt.difference(DateTime.now());
    _expiryTimer = Timer(
      remaining.isNegative ? Duration.zero : remaining,
      () => unawaited(_expirePlayback()),
    );
  }

  Future<void> _expirePlayback() async {
    await _saveProgress(flush: true);
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      _detachControllerListener(controller);
      _controller = null;
      await _disposeController(controller);
    }
    await _disposeYoutubePlayer();
    if (mounted) setState(() => _expired = true);
  }

  void _attachControllerListener(VideoPlayerController controller) {
    void listener() => _onVideoChanged(controller);

    _controllerListener = listener;
    controller.addListener(listener);
  }

  void _detachControllerListener(VideoPlayerController controller) {
    final listener = _controllerListener;
    if (listener == null) return;
    controller.removeListener(listener);
    _controllerListener = null;
  }

  void _onVideoChanged(VideoPlayerController controller) {
    if (!mounted || !identical(controller, _controller)) return;
    final value = controller.value;
    if (value.hasError) {
      setState(() {
        _playerFailure = const NetworkFailure('Lecture video playback failed.');
      });
      controller.pause();
      return;
    }
    final positionSeconds = value.position.inSeconds;
    if (value.isPlaying) {
      final delta = positionSeconds - _lastPositionSeconds;
      if (delta > 0 && delta <= 3) _watchedSeconds += delta;
    }
    _lastPositionSeconds = positionSeconds;
    final completionPolicy = switch (_api.state.playback[_key]) {
      RequestSuccess(:final data) => data.completionPolicy,
      _ => null,
    };
    final durationSeconds = value.duration.inSeconds;
    final mayRequestCompletion = completionPolicy != null &&
        durationSeconds > 0 &&
        _watchedSeconds / durationSeconds >=
            completionPolicy.minimumWatchedRatio;
    if (value.isCompleted &&
        !_completed &&
        !_completionRequested &&
        mayRequestCompletion) {
      _completionRequested = true;
      _saveProgress(completed: true, flush: true);
    } else {
      _progressCoordinator.record(
        positionSeconds,
        watchedSeconds: _watchedSeconds,
        flush: !value.isPlaying,
      );
    }
    setState(() {});
  }

  Future<void> _saveProgress({
    bool completed = false,
    bool flush = true,
  }) async {
    if (!lectureProgressTrackingEnabled) return;
    final controller = _controller;
    final youtube = _youtubeController;
    if (controller != null && controller.value.isInitialized) {
      _lastPositionSeconds = controller.value.position.inSeconds;
    } else if (youtube == null) {
      return;
    }
    _progressCoordinator.record(
      _lastPositionSeconds,
      watchedSeconds: _watchedSeconds,
      completed: completed,
      flush: flush,
    );
    if (flush) await _progressCoordinator.flushPending();
  }

  Future<void> _persistProgressToServer(
    int positionSeconds, {
    required int watchedSeconds,
    required bool completed,
  }) async {
    if (!lectureProgressTrackingEnabled) return;
    if (_currentAccountId() != _accountId) {
      throw const RequestCancelledFailure(
          'Playback progress belongs to a different account.');
    }
    await _api.saveProgress(
      widget.courseId,
      widget.lectureId,
      positionSeconds: positionSeconds,
      watchedSeconds: watchedSeconds,
      completed: completed,
    );
    final request = _api.state.progress[_key];
    switch (request) {
      case RequestSuccess<ApiLectureProgressDto>(:final data):
        if (mounted) {
          setState(() {
            _completed = data.completed;
            _progressFailure = null;
          });
        }
      case RequestFailure<ApiLectureProgressDto>(:final failure):
        throw failure;
      default:
        throw const ServerFailure(
            'The server did not confirm lecture progress.');
    }
  }

  Future<void> _configureFullscreen() async {
    try {
      if (_fullscreenLeaseAcquired) return;
      _fullscreenLeaseAcquired = true;
      await FullscreenPresentationService.acquire();
      if (_disposed) await _restoreFullscreenConfiguration();
    } on PlatformException catch (error, stackTrace) {
      AppLogger.warning(
        'Fullscreen presentation configuration failed',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }

  Future<void> _restoreFullscreenConfiguration() async {
    try {
      if (!_fullscreenLeaseAcquired) return;
      _fullscreenLeaseAcquired = false;
      await FullscreenPresentationService.release();
    } on PlatformException catch (error, stackTrace) {
      AppLogger.warning(
        'Fullscreen presentation restoration failed',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }

  Future<void> _playOrReplay(VideoPlayerController controller) async {
    if (controller.value.isCompleted) {
      await controller.seekTo(Duration.zero);
    }
    await controller.play();
  }

  Future<void> _switchLecture(String lectureId) async {
    if (_openingFullscreen || _disposed || lectureId == widget.lectureId) {
      return;
    }
    _openingFullscreen = true;
    try {
      await _saveProgress(flush: true);
      final controller = _controller;
      _controller = null;
      if (controller != null) {
        _detachControllerListener(controller);
        await _disposeController(controller);
      }
      await _disposeYoutubePlayer();
      if (!mounted) return;
      _authorizationCancel?.cancel('Lecture changed');
      _lectureCancel?.cancel('Lecture changed');
      _progressReadCancel?.cancel('Lecture changed');
      context.pushReplacementNamed(
        widget.fullscreen ? 'dentalPlayerFullscreen' : 'dentalPlayer',
        pathParameters: {
          'module': widget.courseId,
          'lecture': lectureId,
        },
      );
    } finally {
      _openingFullscreen = false;
    }
  }

  Future<void> _navigateToCurriculum() async {
    await _saveProgress(flush: true);
    if (!mounted) return;
    _authorizationCancel?.cancel('Left lecture player');
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      _detachControllerListener(controller);
      await _disposeController(controller);
    }
    await _disposeYoutubePlayer();
    if (mounted) {
      context.pushReplacementNamed(
        'dentalModule',
        pathParameters: {'id': widget.courseId},
      );
    }
  }

  Future<void> _toggleFullscreenRoute() async {
    if (_openingFullscreen) return;
    _openingFullscreen = true;
    try {
      await _saveProgress(flush: true);
      if (!mounted) return;
      context.replaceNamed(
        widget.fullscreen ? 'dentalPlayer' : 'dentalPlayerFullscreen',
        pathParameters: {
          'module': widget.courseId,
          'lecture': widget.lectureId,
        },
      );
    } finally {
      _openingFullscreen = false;
    }
  }

  void _handleFullscreenBack(bool didPop) {
    if (!didPop && widget.fullscreen) {
      unawaited(_toggleFullscreenRoute());
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CandidateApiCubit>().state;
    final authorization = state.playback[_key];
    final progressRequest = state.progress[_key];
    final lectureDetailRequest = state.lectureDetails[_key];
    final courseRequest = state.courses[widget.courseId];
    final lecturesRequest = state.lectures[widget.courseId];
    final lectures = switch (lecturesRequest) {
      RequestSuccess(:final data) => data.items,
      _ => const <ApiLectureDto>[],
    };
    final currentIndex =
        lectures.indexWhere((lecture) => lecture.id == widget.lectureId);
    final auth = switch (authorization) {
      RequestSuccess(:final data) => data,
      _ => null,
    };
    final lecture = switch (lectureDetailRequest) {
      RequestSuccess(:final data) => data,
      _ => null,
    };
    final course = switch (courseRequest) {
      RequestSuccess(:final data) => data,
      _ => null,
    };
    final allowSeeking = auth?.completionPolicy?.allowSeeking ?? true;
    final isYoutubePlayback = auth?.source is YouTubeVideoSource;
    return PopScope(
      canPop: !widget.fullscreen,
      onPopInvokedWithResult: (didPop, _) => _handleFullscreenBack(didPop),
      child: BlocListener<CandidateApiCubit, CandidateApiState>(
        listenWhen: (_, current) =>
            (_controller != null || _youtubeController != null) &&
            !current.playback.containsKey(_key),
        listener: (_, __) => unawaited(_revokePlayback()),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MedicalScreen(
              title: widget.fullscreen
                  ? 'dental.fullscreen'.tr()
                  : 'dental.player'.tr(),
              showAppBar: !widget.fullscreen,
              children: [
                if (lecture != null) ...[
                  Text(lecture.title, style: context.textTheme.titleLarge),
                  if (course != null || lecture.durationSeconds > 0)
                    Text(
                      [
                        if (course != null) course.title,
                        if (lecture.durationSeconds > 0)
                          _formatDuration(
                            Duration(seconds: lecture.durationSeconds),
                          ),
                      ].join(' · '),
                      style: context.textTheme.bodySmall,
                    ),
                  if (lecture.chapterTitle?.isNotEmpty ?? false)
                    Text(lecture.chapterTitle!),
                ],
                if (_missingVideo)
                  MedicalEmpty(
                    icon: Icons.videocam_off_outlined,
                    title: 'dental.videoUnavailable'.tr(),
                    message: 'dental.noVideoAttached'.tr(),
                  )
                else if (_initializing ||
                    authorization == null ||
                    authorization is RequestInitial ||
                    authorization is RequestLoading)
                  const MedicalVideoSkeleton()
                else if (_expired || _playerFailure is AccessExpiredFailure)
                  MedicalEmpty(
                    icon: Icons.lock_clock_outlined,
                    title: 'dental.accessExpired'.tr(),
                    message: 'dental.accessExpired'.tr(),
                    action: AppButton(
                        label: 'dental.retry'.tr(), onPressed: _authorize),
                  )
                else if (_playerFailure != null)
                  _RemoteLectureError(
                      failure: _playerFailure!, retry: _authorize)
                else if (auth == null)
                  const MedicalVideoSkeleton()
                else ...[
                  if (auth.source case YouTubeVideoSource(:final videoId))
                    if (_youtubeController case final youtube?)
                      LectureYoutubePlayer(
                        controller: youtube,
                        videoId: videoId,
                        startSeconds: _youtubeResumeSeconds,
                        allowSeeking: allowSeeking,
                        onRetry: _authorize,
                      )
                    else
                      const MedicalVideoSkeleton()
                  else if (_controller case final controller?)
                    AspectRatio(
                      aspectRatio: controller.value.aspectRatio,
                      child: LayoutBuilder(
                        builder: (context, constraints) => GestureDetector(
                          onDoubleTapDown: (details) => _doubleTapX =
                              details.localPosition.dx / constraints.maxWidth,
                          onDoubleTap: () => unawaited(_seek(
                            controller,
                            (_doubleTapX ?? 0.5) < 0.5 ? -10 : 10,
                          )),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              VideoPlayer(controller),
                              if (controller.value.isBuffering)
                                Center(
                                  child: CircularProgressIndicator(
                                      color: context.colors.primary),
                                ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    const MedicalVideoSkeleton(),
                  if (!isYoutubePlayback)
                    if (_controller case final controller?)
                      VideoProgressIndicator(
                        controller,
                        allowScrubbing: allowSeeking,
                        colors: VideoProgressColors(
                          playedColor: context.colors.primary,
                          bufferedColor:
                              context.colors.primary.withValues(alpha: 0.3),
                          backgroundColor: context.colors.outlineVariant,
                        ),
                      ),
                  if (!isYoutubePlayback)
                    if (_controller case final controller?) ...[
                      Row(children: [
                        IconButton(
                          tooltip: 'dental.seekBack'.tr(),
                          onPressed: allowSeeking
                              ? () => _seek(controller, -10)
                              : null,
                          icon: const Icon(Icons.replay_10),
                        ),
                        Expanded(
                          child: AppButton(
                            label: controller.value.isPlaying
                                ? 'dental.pause'.tr()
                                : 'dental.play'.tr(),
                            onPressed: controller.value.isPlaying
                                ? controller.pause
                                : () => _playOrReplay(controller),
                          ),
                        ),
                        IconButton(
                          tooltip: 'dental.seekForward'.tr(),
                          onPressed:
                              allowSeeking ? () => _seek(controller, 10) : null,
                          icon: const Icon(Icons.forward_10),
                        ),
                        PopupMenuButton<double>(
                          tooltip: 'dental.playbackSpeed'.tr(),
                          initialValue: controller.value.playbackSpeed,
                          onSelected: controller.setPlaybackSpeed,
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 0.5, child: Text('0.5×')),
                            PopupMenuItem(value: 1, child: Text('1×')),
                            PopupMenuItem(value: 1.5, child: Text('1.5×')),
                            PopupMenuItem(value: 2, child: Text('2×')),
                          ],
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.sm),
                            child: Text('${controller.value.playbackSpeed}×'),
                          ),
                        ),
                      ]),
                      AppButton(
                        label: (widget.fullscreen
                                ? 'dental.exitFullscreen'
                                : 'dental.fullscreen')
                            .tr(),
                        variant: ButtonVariant.outline,
                        onPressed: widget.fullscreen
                            ? () => _exitFullscreen(controller)
                            : _toggleFullscreenRoute,
                      ),
                      Text(
                          '${_formatDuration(controller.value.position)} / ${_formatDuration(controller.value.duration)}'),
                    ],
                  Row(children: [
                    IconButton(
                      tooltip: 'dental.previousLecture'.tr(),
                      onPressed: currentIndex > 0
                          ? () => _switchLecture(lectures[currentIndex - 1].id)
                          : null,
                      icon: const Icon(Icons.skip_previous),
                    ),
                    IconButton(
                      tooltip: 'dental.nextLecture'.tr(),
                      onPressed: currentIndex >= 0 &&
                              currentIndex + 1 < lectures.length
                          ? () => _switchLecture(lectures[currentIndex + 1].id)
                          : null,
                      icon: const Icon(Icons.skip_next),
                    ),
                    TextButton(
                      onPressed: _navigateToCurriculum,
                      child: Text('dental.lectures'.tr()),
                    ),
                  ]),
                  AppButton(
                    label: 'dental.lectureQuiz'.tr(),
                    variant: ButtonVariant.outline,
                    onPressed: () => _openRelated('dentalQuiz'),
                  ),
                  AppButton(
                    label: 'dental.lectureAsk'.tr(),
                    variant: ButtonVariant.outline,
                    onPressed: () => _openRelated('dentalAsk'),
                  ),
                  if (lectureProgressTrackingEnabled &&
                      _progressFailure != null)
                    _RemoteLectureError(
                        failure: _progressFailure!,
                        retry: () => _saveProgress()),
                  if (lectureProgressTrackingEnabled && _completed)
                    Text('dental.completed'.tr()),
                  if (!_networkAvailable) Text('dental.connectionError'.tr()),
                  if (lectureProgressTrackingEnabled &&
                      progressRequest is RequestSuccess)
                    Text('dental.progressSaved'.tr()),
                ],
              ],
            ),
            if ((_screenCaptured || _lifecycleBlocked) && !isYoutubePlayback)
              const ColoredBox(color: Colors.black),
          ],
        ),
      ),
    );
  }

  Future<void> _openRelated(String routeName) async {
    final controller = _controller;
    if (controller != null && controller.value.isPlaying) {
      await controller.pause();
    }
    final youtube = _youtubeController;
    if (youtube?.value.playerState == PlayerState.playing) {
      await youtube!.pauseVideo();
    }
    await _saveProgress(flush: true);
    if (!mounted) return;
    await context.pushNamed(routeName, pathParameters: {
      'module': widget.courseId,
      'lecture': widget.lectureId,
    });
  }

  Future<void> _revokePlayback() async {
    _expiryTimer?.cancel();
    final controller = _controller;
    _controller = null;
    if (controller != null) {
      _detachControllerListener(controller);
      await _disposeController(controller);
    }
    await _disposeYoutubePlayer();
    if (mounted) {
      setState(() {
        _expired = true;
        _playerFailure =
            const UnauthorizedFailure('Playback authorization was cleared.');
      });
    }
  }

  Future<void> _seek(VideoPlayerController controller, int deltaSeconds) async {
    final policy = switch (_api.state.playback[_key]) {
      RequestSuccess(:final data) => data.completionPolicy,
      _ => null,
    };
    if (policy?.allowSeeking == false) return;
    final next = (controller.value.position.inSeconds + deltaSeconds)
        .clamp(0, (controller.value.duration.inSeconds - 1).clamp(0, 1 << 30));
    await controller.seekTo(Duration(seconds: next));
    await _saveProgress();
  }

  Future<void> _exitFullscreen(VideoPlayerController controller) async {
    await controller.pause();
    await _saveProgress(flush: true);
    if (mounted) await _toggleFullscreenRoute();
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_captureSubscription?.cancel());
    unawaited(_networkSubscription?.cancel());
    unawaited(ProtectedContentService.release());
    _authorizationCancel?.cancel('Lecture player disposed');
    _lecturesCancel?.cancel('Lecture player disposed');
    _lectureCancel?.cancel('Lecture player disposed');
    _progressReadCancel?.cancel('Lecture player disposed');
    _expiryTimer?.cancel();
    unawaited(_saveProgress(flush: true));
    unawaited(_progressCoordinator.flushPending());
    unawaited(_progressCoordinator.close());
    unawaited(_restoreFullscreenConfiguration());
    _api.clearPlaybackAuthorization(widget.courseId, widget.lectureId);
    final controller = _controller;
    if (controller != null) {
      _detachControllerListener(controller);
      unawaited(_disposeController(controller));
    }
    unawaited(_disposeYoutubePlayer());
    super.dispose();
  }

  Future<void> _disposeYoutubePlayer() async {
    final positionSubscription = _youtubePositionSubscription;
    _youtubePositionSubscription = null;
    final valueSubscription = _youtubeValueSubscription;
    _youtubeValueSubscription = null;
    await positionSubscription?.cancel();
    await valueSubscription?.cancel();
    final controller = _youtubeController;
    _youtubeController = null;
    if (controller == null) return;
    try {
      await controller.close();
    } catch (_) {
      AppLogger.warning('YouTube player disposal failed',
          category: LogCategory.app);
    }
  }

  Future<void> _disposeController(VideoPlayerController controller) async {
    try {
      await controller.pause();
      await controller.dispose();
    } catch (_) {
      AppLogger.warning(
        'Video controller disposal failed',
        category: LogCategory.app,
      );
    }
  }
}
