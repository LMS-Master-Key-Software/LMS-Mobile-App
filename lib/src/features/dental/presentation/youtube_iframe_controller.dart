import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../domain/video_provider_config.dart';
import '../domain/youtube_video_id.dart';

/// Builds the controller used by every lecture player.
///
/// The controller is created without cueing a video: in
/// `youtube_player_iframe` 6.0.2 the cue that `fromVideoId` queues is issued
/// before the IFrame player can accept it, so the embed stays empty and the
/// API answers with error 2 (invalid parameter). [LectureYoutubePlayer] cues
/// the video once the player is ready instead.
///
/// YouTube's own control bar is disabled (`controls=0`) because the app renders
/// its own controls over the video surface. Provider branding is suppressed as
/// far as the IFrame API allows: annotations and in-video cards are turned off
/// (`iv_load_policy=3`) and related videos are restricted. Whatever the embed
/// still paints — the watermark and the title chrome — is covered by
/// [LectureYoutubePlayer]'s brand mask.
YoutubePlayerController createYouTubeIFrameController({
  required String videoId,
  required String languageCode,
  int? startSeconds,
}) {
  if (!YouTubeVideoId.isValid(videoId)) {
    throw const FormatException('Invalid YouTube video identifier.');
  }

  final language = languageCode == 'ar' ? 'ar' : 'en';
  return YoutubePlayerController(
    // Keyed by the video so the package's player id changes between lectures.
    key: videoId,
    params: YoutubePlayerParams(
      showControls: false,
      showFullscreenButton: false,
      enableKeyboard: false,
      enableCaption: false,
      playsInline: true,
      // Annotations and end cards carry provider branding and outbound links.
      showVideoAnnotations: false,
      strictRelatedVideos: true,
      interfaceLanguage: language,
      captionLanguage: language,
      origin: VideoProviderConfig.youtubePlayerOrigin,
    ),
  );
}
