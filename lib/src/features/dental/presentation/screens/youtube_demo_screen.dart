import 'dart:async';

import 'package:cources/src/imports/imports.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../learning/presentation/widgets/medical_ui.dart';
import '../../domain/video_provider_config.dart';
import '../../domain/youtube_video_id.dart';
import '../widgets/lecture_youtube_player.dart';
import '../youtube_iframe_controller.dart';

class YouTubeDemoScreen extends StatefulWidget {
  const YouTubeDemoScreen({super.key});

  @override
  State<YouTubeDemoScreen> createState() => _YouTubeDemoScreenState();
}

class _YouTubeDemoScreenState extends State<YouTubeDemoScreen>
    with WidgetsBindingObserver {
  YoutubePlayerController? _controller;
  StreamSubscription<YoutubePlayerValue>? _valueSubscription;
  Timer? _loadingTimeout;
  bool _loading = true;
  bool _unavailable = false;
  bool _configurationMissing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _createPlayer();
    });
  }

  void _createPlayer() {
    if (!VideoProviderConfig.youtubeDemoEnabled) {
      setState(() {
        _loading = false;
        _unavailable = true;
        _configurationMissing = true;
      });
      return;
    }

    const videoId = VideoProviderConfig.youtubeDemoVideoId;
    if (!YouTubeVideoId.isValid(videoId)) {
      setState(() {
        _loading = false;
        _unavailable = true;
        _configurationMissing = true;
      });
      return;
    }

    try {
      final controller = createYouTubeIFrameController(
        videoId: videoId,
        languageCode: context.locale.languageCode,
      );
      _controller = controller;
      _valueSubscription = controller.stream.listen(_onPlayerValue);
      setState(() {
        _loading = true;
        _unavailable = false;
        _configurationMissing = false;
      });
      _loadingTimeout?.cancel();
      _loadingTimeout = Timer(const Duration(seconds: 20), () {
        if (!mounted || !_loading) return;
        AppLogger.warning(
          'YouTube demo player timed out before becoming ready',
          category: LogCategory.app,
        );
        setState(() {
          _loading = false;
          _unavailable = true;
        });
      });
    } on FormatException {
      setState(() {
        _loading = false;
        _unavailable = true;
        _configurationMissing = true;
      });
    } catch (error, stackTrace) {
      AppLogger.warning(
        'YouTube demo player initialization failed',
        category: LogCategory.app,
        error: error,
        stackTrace: stackTrace,
      );
      setState(() {
        _loading = false;
        _unavailable = true;
        _configurationMissing = false;
      });
    }
  }

  void _onPlayerValue(YoutubePlayerValue value) {
    if (!mounted) return;
    if (value.hasError) {
      AppLogger.warning(
        'YouTube demo player reported an error',
        category: LogCategory.app,
        context: {'error': value.error.name},
      );
      _loadingTimeout?.cancel();
      unawaited(_controller?.pauseVideo());
      if (!_unavailable) {
        setState(() {
          _loading = false;
          _unavailable = true;
        });
      }
    } else if (_loading && value.playerState != PlayerState.unknown) {
      _loadingTimeout?.cancel();
      setState(() => _loading = false);
    }
  }

  Future<void> _retry() async {
    _loadingTimeout?.cancel();
    await _disposePlayer();
    if (!mounted) return;
    setState(() {
      _loading = true;
      _unavailable = false;
    });
    _createPlayer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      unawaited(_controller?.pauseVideo());
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return MedicalScreen(
      title: 'dental.youtubeDemo'.tr(),
      children: [
        Text(
          'dental.youtubeDemoNotice'.tr(),
          style: context.textTheme.bodySmall,
        ),
        if (_unavailable)
          MedicalEmpty(
            icon: Icons.videocam_off_outlined,
            title: 'dental.videoUnavailable'.tr(),
            message: (_configurationMissing
                    ? 'dental.youtubeDemoConfiguration'
                    : 'dental.youtubeDemoUnavailable')
                .tr(),
            action: AppButton(
              label: 'dental.retry'.tr(),
              onPressed: () => unawaited(_retry()),
            ),
          )
        else if (controller != null) ...[
          LectureYoutubePlayer(
            controller: controller,
            videoId: VideoProviderConfig.youtubeDemoVideoId,
            onRetry: _retry,
          ),
        ] else if (_loading)
          const Center(child: CircularProgressIndicator()),
      ],
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _loadingTimeout?.cancel();
    unawaited(_disposePlayer());
    super.dispose();
  }

  Future<void> _disposePlayer() async {
    final subscription = _valueSubscription;
    _valueSubscription = null;
    await subscription?.cancel();
    final controller = _controller;
    _controller = null;
    try {
      await controller?.close();
    } catch (_) {
      AppLogger.warning(
        'YouTube demo player disposal failed',
        category: LogCategory.app,
      );
    }
  }
}
