import 'dart:async';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../../utils/logger.dart';
import 'lecture_player_presentation.dart';

/// Brand palette for the player surface. The controls sit on top of a black
/// video surface in both themes, so they do not follow the app colour scheme.
const _burgundy = Color(0xFF450E20);
const _gold = Color(0xFFF0CA68);

/// The lecture player used by both the demo screen and the authenticated
/// lecture player.
///
/// YouTube's own control bar is disabled in [createYouTubeIFrameController];
/// these controls drive the IFrame API directly. The provider branding the
/// IFrame API still paints over the video — the corner watermark, the title
/// chrome shown while the video is not playing, and the end screen — is hidden
/// by [_BrandMask], which paints the player's own black over those regions.
class LectureYoutubePlayer extends StatefulWidget {
  const LectureYoutubePlayer({
    super.key,
    required this.controller,
    required this.videoId,
    this.startSeconds = 0,
    this.allowSeeking = true,
    this.onRetry,
    this.minHeight = 200,
  });

  final YoutubePlayerController controller;

  /// Cued by this widget once the IFrame player is ready.
  final String videoId;

  /// Resume point applied when the video is cued.
  final int startSeconds;

  /// Server-owned completion policy: when false the scrubber and the seek
  /// actions are disabled.
  final bool allowSeeking;

  /// Invoked by the error overlay's retry action.
  final Future<void> Function()? onRetry;

  final double minHeight;

  @override
  State<LectureYoutubePlayer> createState() => _LectureYoutubePlayerState();
}

class _LectureYoutubePlayerState extends State<LectureYoutubePlayer> {
  /// Remembered for the lifetime of the session so switching lectures keeps
  /// the chosen speed.
  static double _sessionPlaybackRate = 1;

  static const _cueAttemptLimit = 40;

  static const _cueRetryDelay = Duration(milliseconds: 500);

  /// True while a fullscreen entered from the fullscreen button is active.
  ///
  /// The controller clears `fullScreenOption.locked` by the time the exit
  /// callback runs, so the entry mode is remembered here instead.
  bool _lockedFullscreen = false;

  Timer? _cueTimer;
  int _cueAttempts = 0;

  StreamSubscription<YoutubeVideoState>? _videoStateSubscription;
  StreamSubscription<YoutubePlayerValue>? _valueSubscription;
  Timer? _hideControlsTimer;
  Timer? _seekFeedbackTimer;

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  double _bufferedFraction = 0;
  double _playbackRate = 1;
  List<double> _availableRates = const [1];
  PlayerState _playerState = PlayerState.unknown;
  YoutubeError _error = YoutubeError.none;
  bool _controlsVisible = true;
  bool _dragging = false;
  double _dragSeconds = 0;
  bool _ratesRequested = false;
  bool _rateApplied = false;
  bool _videoCued = false;
  bool _cueFailed = false;
  int? _seekFeedbackSeconds;

  /// True only for an error the candidate should see: a failure reported after
  /// the lecture was cued, or a cue that could not be issued at all.
  bool get _hasBlockingError =>
      _cueFailed || (_error != YoutubeError.none && _videoCued);

  bool get _isPlaying => _playerState == PlayerState.playing;
  bool get _isEnded => _playerState == PlayerState.ended;
  bool get _isBuffering =>
      !_videoCued ||
      _playerState == PlayerState.buffering ||
      _playerState == PlayerState.unStarted ||
      _playerState == PlayerState.unknown;

  @override
  void initState() {
    super.initState();
    _playbackRate = _sessionPlaybackRate;
    widget.controller.setFullScreenListener(_onFullscreenChanged);
    _subscribe(widget.controller);
    _startCueing();
    unawaited(LecturePlayerPresentation.allowRotation());
  }

  /// Cues the lecture as soon as the IFrame player can accept the call.
  ///
  /// The cue is issued directly on the player object instead of through the
  /// package's queueing helpers: in 6.0.2 the queued cue is delivered before
  /// the player accepts it, which leaves the embed empty and the API answering
  /// with error 2. The script is re-sent on a timer and never awaited, so a
  /// call made before the web view is ready costs nothing; [_onValue] stops the
  /// timer as soon as the player reports a state.
  ///
  /// [LectureYoutubePlayer.videoId] is validated against
  /// `^[A-Za-z0-9_-]{11}$` before a controller is built, so it is safe to
  /// embed in the script.
  void _startCueing() {
    _cueTimer?.cancel();
    _cueAttempts = 0;
    _sendCue();
    _cueTimer = Timer.periodic(_cueRetryDelay, (timer) {
      if (!mounted || _videoCued) {
        timer.cancel();
        return;
      }
      if (++_cueAttempts >= _cueAttemptLimit) {
        timer.cancel();
        setState(() => _cueFailed = true);
        return;
      }
      _sendCue();
    });
  }

  void _sendCue() {
    final startSeconds = widget.startSeconds > 0 ? widget.startSeconds : 0;
    final script = 'if (typeof player !== "undefined" && player.cueVideoById) '
        '{ player.cueVideoById({"videoId":"${widget.videoId}",'
        '"startSeconds":$startSeconds}); }';
    unawaited(
      widget.controller.webViewController.runJavaScript(script).catchError(
            // Thrown while the web view cannot evaluate scripts yet; the timer
            // retries.
            (Object _) {},
          ),
    );
  }

  void _subscribe(YoutubePlayerController controller) {
    _videoStateSubscription = controller.videoStateStream.listen(
      _onVideoState,
      onError: (Object error, StackTrace stackTrace) => AppLogger.warning(
        'Lecture player position stream failed',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      ),
    );
    _valueSubscription = controller.stream.listen(
      _onValue,
      onError: (Object error, StackTrace stackTrace) => AppLogger.warning(
        'Lecture player state stream failed',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      ),
    );
  }

  Future<void> _unsubscribe() async {
    final videoState = _videoStateSubscription;
    final value = _valueSubscription;
    _videoStateSubscription = null;
    _valueSubscription = null;
    await videoState?.cancel();
    await value?.cancel();
  }

  void _onVideoState(YoutubeVideoState state) {
    if (!mounted) return;
    setState(() {
      if (!_dragging) _position = state.position;
      _bufferedFraction = state.loadedFraction.clamp(0, 1).toDouble();
    });
  }

  void _onValue(YoutubePlayerValue value) {
    if (!mounted) return;
    final duration = value.metaData.duration;
    setState(() {
      if (!_videoCued && value.playerState != PlayerState.unknown) {
        _videoCued = true;
        _cueTimer?.cancel();
      }
      _playerState = value.playerState;
      _error = value.error;
      if (duration > Duration.zero) _duration = duration;
      if (!_dragging && value.playbackRate > 0) {
        _playbackRate = value.playbackRate;
      }
    });
    // Before the cue lands the embed carries no video and the API reports
    // error 2; that is expected and must not surface as a playback failure.
    if (_hasBlockingError) {
      _hideControlsTimer?.cancel();
      if (!_controlsVisible) setState(() => _controlsVisible = true);
      return;
    }
    if (value.playerState != PlayerState.unknown) {
      unawaited(_loadAvailableRates());
      unawaited(_applySessionRate());
    }
    if (_isPlaying) {
      _scheduleHideControls();
    } else {
      _hideControlsTimer?.cancel();
      if (!_controlsVisible) setState(() => _controlsVisible = true);
    }
  }

  Future<void> _loadAvailableRates() async {
    if (_ratesRequested) return;
    _ratesRequested = true;
    try {
      final rates = await widget.controller.availablePlaybackRates;
      if (!mounted || rates.isEmpty) return;
      final sorted = rates.toSet().toList()..sort();
      setState(() => _availableRates = sorted);
    } catch (error, stackTrace) {
      _ratesRequested = false;
      AppLogger.warning(
        'Lecture player playback rates unavailable',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }

  Future<void> _applySessionRate() async {
    if (_rateApplied || _sessionPlaybackRate == 1) return;
    _rateApplied = true;
    try {
      widget.controller.setPlaybackRate(_sessionPlaybackRate);
    } catch (error, stackTrace) {
      AppLogger.warning(
        'Lecture player could not restore the session playback rate',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }

  void _onFullscreenChanged(bool fullscreen) {
    if (!fullscreen) {
      // How fullscreen was entered decides how to leave it. A button-forced
      // landscape has to be released by pinning portrait first; a
      // rotation-triggered one is already following the device, so widening
      // the orientations is enough.
      final wasLocked = _lockedFullscreen;
      _lockedFullscreen = false;
      unawaited(wasLocked
          ? LecturePlayerPresentation.exitLockedFullscreen()
          : LecturePlayerPresentation.allowRotation());
      return;
    }
    // `locked` is true only when fullscreen was requested explicitly; a
    // rotation-triggered fullscreen must keep portrait available so rotating
    // back can exit again.
    final locked = widget.controller.value.fullScreenOption.locked;
    _lockedFullscreen = locked;
    unawaited(locked
        ? LecturePlayerPresentation.enterLockedFullscreen()
        : LecturePlayerPresentation.enterRotatedFullscreen());
  }

  void _scheduleHideControls() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted || !_isPlaying || _dragging) return;
      setState(() => _controlsVisible = false);
    });
  }

  void _showControls() {
    _hideControlsTimer?.cancel();
    if (!_controlsVisible) setState(() => _controlsVisible = true);
    if (_isPlaying) _scheduleHideControls();
  }

  void _toggleControls() {
    if (_controlsVisible) {
      _hideControlsTimer?.cancel();
      setState(() => _controlsVisible = false);
    } else {
      _showControls();
    }
  }

  Future<void> _togglePlayPause() async {
    _showControls();
    try {
      if (_isEnded) {
        await _replay();
      } else if (_isPlaying) {
        await widget.controller.pauseVideo();
      } else {
        await widget.controller.playVideo();
      }
    } catch (error, stackTrace) {
      AppLogger.warning(
        'Lecture player play/pause failed',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }

  Future<void> _replay() async {
    try {
      await widget.controller.seekTo(seconds: 0, allowSeekAhead: true);
      await widget.controller.playVideo();
    } catch (error, stackTrace) {
      AppLogger.warning(
        'Lecture player replay failed',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }

  Future<void> _seekBy(int deltaSeconds) async {
    if (!widget.allowSeeking) return;
    final duration = _duration;
    final target = _position.inSeconds + deltaSeconds;
    final maxSeconds =
        duration > Duration.zero ? duration.inSeconds : target.clamp(0, target);
    final clamped = target.clamp(0, maxSeconds <= 0 ? 0 : maxSeconds);
    setState(() {
      _position = Duration(seconds: clamped);
      _seekFeedbackSeconds = deltaSeconds;
    });
    _seekFeedbackTimer?.cancel();
    _seekFeedbackTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _seekFeedbackSeconds = null);
    });
    _showControls();
    try {
      await widget.controller
          .seekTo(seconds: clamped.toDouble(), allowSeekAhead: true);
    } catch (error, stackTrace) {
      AppLogger.warning(
        'Lecture player seek failed',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }

  /// Double tap uses the physical side of the surface, so the gesture is the
  /// same in Arabic: the right half always seeks forward.
  void _onDoubleTapDown(TapDownDetails details, double width) {
    if (width <= 0) return;
    final forward = details.localPosition.dx >= width / 2;
    unawaited(_seekBy(forward ? 10 : -10));
  }

  Future<void> _setPlaybackRate(double rate) async {
    _showControls();
    setState(() => _playbackRate = rate);
    _sessionPlaybackRate = rate;
    try {
      widget.controller.setPlaybackRate(rate);
    } catch (error, stackTrace) {
      AppLogger.warning(
        'Lecture player playback rate change failed',
        error: error,
        stackTrace: stackTrace,
        category: LogCategory.app,
      );
    }
  }

  Future<void> _toggleFullscreen() async {
    _showControls();
    widget.controller.toggleFullScreen();
  }

  Future<void> _retry() async {
    final retry = widget.onRetry;
    setState(() {
      _error = YoutubeError.none;
      _cueFailed = false;
    });
    if (retry != null) {
      await retry();
      return;
    }
    if (!_videoCued) {
      _startCueing();
      return;
    }
    await _replay();
  }

  @override
  void dispose() {
    _cueTimer?.cancel();
    _hideControlsTimer?.cancel();
    _seekFeedbackTimer?.cancel();
    unawaited(_unsubscribe());
    unawaited(LecturePlayerPresentation.restoreAppDefault());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = width * 9 / 16;
        return SizedBox(
          height: height < widget.minHeight ? widget.minHeight : height,
          child: YoutubePlayer(
            controller: widget.controller,
            aspectRatio: 16 / 9,
            backgroundColor: const Color(0xFF000000),
            enableFullScreenOnVerticalDrag: false,
            controlsBuilder: (context, isFullscreen) =>
                _controls(context, isFullscreen),
          ),
        );
      },
    );
  }

  Widget _controls(BuildContext context, bool isFullscreen) {
    if (_hasBlockingError) {
      return _ErrorOverlay(onRetry: () => unawaited(_retry()));
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _toggleControls,
              onDoubleTapDown: (details) => _onDoubleTapDown(details, width),
              onDoubleTap: () {},
              child: const SizedBox.expand(),
            ),
            IgnorePointer(
              child: _BrandMask(
                height: constraints.maxHeight,
                playing: _isPlaying,
                ended: _isEnded,
              ),
            ),
            if (_isBuffering)
              const Center(
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(color: _gold),
                ),
              ),
            if (_seekFeedbackSeconds case final seconds?)
              _SeekFeedback(seconds: seconds, width: width),
            if (_isEnded && _controlsVisible)
              Center(
                  child: _ReplayButton(onPressed: () => unawaited(_replay()))),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: IgnorePointer(
                ignoring: !_controlsVisible,
                child: AnimatedOpacity(
                  opacity: _controlsVisible ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: _ControlBar(
                    position: _dragging
                        ? Duration(seconds: _dragSeconds.round())
                        : _position,
                    duration: _duration,
                    bufferedFraction: _bufferedFraction,
                    isPlaying: _isPlaying,
                    isEnded: _isEnded,
                    allowSeeking: widget.allowSeeking,
                    playbackRate: _playbackRate,
                    availableRates: _availableRates,
                    isFullscreen: isFullscreen,
                    onPlayPause: () => unawaited(_togglePlayPause()),
                    onSeekBack: () => unawaited(_seekBy(-10)),
                    onSeekForward: () => unawaited(_seekBy(10)),
                    onRateSelected: (rate) => unawaited(_setPlaybackRate(rate)),
                    onFullscreen: () => unawaited(_toggleFullscreen()),
                    onDragStart: (seconds) => setState(() {
                      _dragging = true;
                      _dragSeconds = seconds;
                      _hideControlsTimer?.cancel();
                    }),
                    onDragUpdate: (seconds) =>
                        setState(() => _dragSeconds = seconds),
                    onDragEnd: (seconds) {
                      setState(() {
                        _dragging = false;
                        _position = Duration(seconds: seconds.round());
                      });
                      unawaited(widget.controller.seekTo(
                        seconds: seconds,
                        allowSeekAhead: true,
                      ));
                      _showControls();
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Covers the provider branding the IFrame API draws on top of the video.
///
/// The embed is cross-origin, so its markup cannot be styled from here; the
/// only way to hide what it paints is to paint over it. Each region is filled
/// with the player's own background black so it reads as letterboxing:
///
/// * the bottom-trailing watermark, always, since it stays up during playback;
/// * the title chrome, which the embed only shows while the video is not
///   playing — so that band is uncovered again as soon as playback starts;
/// * the whole surface once the video ends, which is when the embed replaces
///   the frame with its own branded suggestion screen.
class _BrandMask extends StatelessWidget {
  const _BrandMask({
    required this.height,
    required this.playing,
    required this.ended,
  });

  final double height;
  final bool playing;
  final bool ended;

  static const _fill = ColoredBox(color: Color(0xFF000000));

  @override
  Widget build(BuildContext context) {
    if (ended) return const SizedBox.expand(child: _fill);
    // The chrome scales with the surface, so the band is proportional with a
    // floor for small players and a ceiling for fullscreen.
    final titleBand = (height * 0.16).clamp(36.0, 64.0);
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!playing)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: titleBand,
            child: _fill,
          ),
        const Positioned(
          bottom: 0,
          right: 0,
          width: 120,
          height: 48,
          child: _fill,
        ),
      ],
    );
  }
}

String formatPlayerDuration(Duration value) {
  final total = value.inSeconds < 0 ? 0 : value.inSeconds;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = total % 60;
  final twoDigitMinutes = minutes.toString().padLeft(2, '0');
  final twoDigitSeconds = seconds.toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:$twoDigitMinutes:$twoDigitSeconds'
      : '$twoDigitMinutes:$twoDigitSeconds';
}

/// Bottom control layer. Anchored to the bottom edge, over the masked corner
/// where the embed paints its watermark.
class _ControlBar extends StatelessWidget {
  const _ControlBar({
    required this.position,
    required this.duration,
    required this.bufferedFraction,
    required this.isPlaying,
    required this.isEnded,
    required this.allowSeeking,
    required this.playbackRate,
    required this.availableRates,
    required this.isFullscreen,
    required this.onPlayPause,
    required this.onSeekBack,
    required this.onSeekForward,
    required this.onRateSelected,
    required this.onFullscreen,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final Duration position;
  final Duration duration;
  final double bufferedFraction;
  final bool isPlaying;
  final bool isEnded;
  final bool allowSeeking;
  final double playbackRate;
  final List<double> availableRates;
  final bool isFullscreen;
  final VoidCallback onPlayPause;
  final VoidCallback onSeekBack;
  final VoidCallback onSeekForward;
  final ValueChanged<double> onRateSelected;
  final VoidCallback onFullscreen;
  final ValueChanged<double> onDragStart;
  final ValueChanged<double> onDragUpdate;
  final ValueChanged<double> onDragEnd;

  @override
  Widget build(BuildContext context) {
    final totalSeconds = duration.inSeconds;
    final maxSeconds = totalSeconds > 0 ? totalSeconds.toDouble() : 1.0;
    final value = position.inSeconds.clamp(0, maxSeconds.round()).toDouble();
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xCC450E20)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 24, 8, 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The timeline always runs left to right, matching YouTube, so it
            // is not mirrored in Arabic.
            Directionality(
              textDirection: ui.TextDirection.ltr,
              child: _Scrubber(
                value: value,
                maxSeconds: maxSeconds,
                bufferedFraction: bufferedFraction,
                enabled: allowSeeking && totalSeconds > 0,
                onDragStart: onDragStart,
                onDragUpdate: onDragUpdate,
                onDragEnd: onDragEnd,
              ),
            ),
            Row(
              children: [
                _ControlButton(
                  icon: isEnded
                      ? Icons.replay
                      : isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                  tooltip: isEnded
                      ? 'dental.replay'.tr()
                      : isPlaying
                          ? 'dental.pause'.tr()
                          : 'dental.play'.tr(),
                  onPressed: onPlayPause,
                ),
                _ControlButton(
                  icon: Icons.replay_10,
                  tooltip: 'dental.seekBack'.tr(),
                  onPressed: allowSeeking ? onSeekBack : null,
                ),
                _ControlButton(
                  icon: Icons.forward_10,
                  tooltip: 'dental.seekForward'.tr(),
                  onPressed: allowSeeking ? onSeekForward : null,
                ),
                Expanded(
                  child: Directionality(
                    textDirection: ui.TextDirection.ltr,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        '${formatPlayerDuration(position)} / ${formatPlayerDuration(duration)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
                _SpeedMenu(
                  playbackRate: playbackRate,
                  availableRates: availableRates,
                  onSelected: onRateSelected,
                ),
                _ControlButton(
                  icon: isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
                  tooltip: (isFullscreen
                          ? 'dental.exitFullscreen'
                          : 'dental.fullscreen')
                      .tr(),
                  onPressed: onFullscreen,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Scrubber extends StatelessWidget {
  const _Scrubber({
    required this.value,
    required this.maxSeconds,
    required this.bufferedFraction,
    required this.enabled,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
  });

  final double value;
  final double maxSeconds;
  final double bufferedFraction;
  final bool enabled;
  final ValueChanged<double> onDragStart;
  final ValueChanged<double> onDragUpdate;
  final ValueChanged<double> onDragEnd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: bufferedFraction,
                minHeight: 4,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation(Colors.white38),
              ),
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: _gold,
              inactiveTrackColor: Colors.transparent,
              thumbColor: _gold,
              overlayColor: const Color(0x33F0CA68),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            ),
            child: Slider(
              value: value.clamp(0, maxSeconds),
              max: maxSeconds,
              onChangeStart: enabled ? onDragStart : null,
              onChanged: enabled ? onDragUpdate : null,
              onChangeEnd: enabled ? onDragEnd : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedMenu extends StatelessWidget {
  const _SpeedMenu({
    required this.playbackRate,
    required this.availableRates,
    required this.onSelected,
  });

  final double playbackRate;
  final List<double> availableRates;
  final ValueChanged<double> onSelected;

  static String _label(double rate) {
    final text = rate == rate.roundToDouble()
        ? rate.toStringAsFixed(0)
        : rate.toString();
    return '$text×';
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<double>(
      tooltip: 'dental.playbackSpeed'.tr(),
      initialValue: availableRates.contains(playbackRate) ? playbackRate : null,
      color: _burgundy,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final rate in availableRates)
          PopupMenuItem<double>(
            value: rate,
            child: Row(
              children: [
                Icon(
                  rate == playbackRate ? Icons.check : null,
                  size: 16,
                  color: _gold,
                ),
                const SizedBox(width: 8),
                Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Text(
                    _label(rate),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        alignment: Alignment.center,
        // The rate reads as a number followed by the multiplication sign in
        // both languages, so it is not mirrored in Arabic.
        child: Directionality(
          textDirection: ui.TextDirection.ltr,
          child: Text(
            _label(playbackRate),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: 24,
      color: Colors.white,
      disabledColor: Colors.white38,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      icon: Icon(icon),
    );
  }
}

class _ReplayButton extends StatelessWidget {
  const _ReplayButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _burgundy.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Tooltip(
          message: 'dental.replay'.tr(),
          child: const SizedBox(
            width: 64,
            height: 64,
            child: Icon(Icons.replay, color: _gold, size: 32),
          ),
        ),
      ),
    );
  }
}

class _SeekFeedback extends StatelessWidget {
  const _SeekFeedback({required this.seconds, required this.width});

  final int seconds;
  final double width;

  @override
  Widget build(BuildContext context) {
    final forward = seconds > 0;
    return Align(
      alignment: forward ? Alignment.centerRight : Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: width * 0.12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _burgundy.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    forward ? Icons.forward_10 : Icons.replay_10,
                    color: _gold,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    forward ? '+10' : '-10',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorOverlay extends StatelessWidget {
  const _ErrorOverlay({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xE6000000),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: _gold, size: 32),
              const SizedBox(height: 8),
              Text(
                'dental.playbackError'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, color: _gold),
                label: Text(
                  'dental.retry'.tr(),
                  style: const TextStyle(color: _gold),
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size(88, 44),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
