enum VideoProvider { youtube, protectedHls, mock }

sealed class VideoPlaybackSource {
  const VideoPlaybackSource();

  VideoProvider get provider;
}

final class YouTubeVideoSource extends VideoPlaybackSource {
  const YouTubeVideoSource(this.videoId);

  final String videoId;

  @override
  VideoProvider get provider => VideoProvider.youtube;
}

final class ProtectedHlsVideoSource extends VideoPlaybackSource {
  const ProtectedHlsVideoSource(this.manifestUri);

  final Uri manifestUri;

  @override
  VideoProvider get provider => VideoProvider.protectedHls;
}

final class MockVideoSource extends VideoPlaybackSource {
  const MockVideoSource();

  @override
  VideoProvider get provider => VideoProvider.mock;
}

class LectureCompletionPolicy {
  const LectureCompletionPolicy({
    required this.minimumWatchedRatio,
    required this.allowSeeking,
  });

  final double minimumWatchedRatio;
  final bool allowSeeking;
}

abstract interface class LecturePlayerController {
  Future<void> play();
  Future<void> pause();
  Future<void> seekTo(Duration position);
  Future<void> setPlaybackSpeed(double speed);
  Future<void> dispose();

  Duration get position;
  Duration get duration;
  bool get isPlaying;
  bool get isBuffering;
}
