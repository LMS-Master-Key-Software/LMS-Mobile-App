import '../../features/dental/domain/lecture_video.dart';
import '../../features/dental/domain/youtube_video_id.dart';

abstract final class LectureVideoSource {
  static const List<String> _youtubeIdKeys = [
    'youtube_id',
    'youtube_video_id',
    'yt_id',
    'video_reference',
  ];

  static const List<String> _ambiguousIdKeys = ['video_id'];

  static const List<String> _streamUrlKeys = [
    'hls_url',
    'manifest_url',
    'stream_url',
    'playback_url',
  ];

  static const List<String> _genericUrlKeys = [
    'video_reference',
    'youtube_url',
    'video_url',
    'url',
    'video_link',
    'link',
    'file_url',
    'source',
    'src',
  ];

  static const List<String> _providerKeys = [
    'video_provider',
    'provider',
    'video_type',
    'source_type',
    'type',
  ];

  static const List<String> _nestedKeys = [
    'video',
    'media',
    'playback',
    'video_data',
    'lecture_video',
  ];

  static VideoPlaybackSource? fromJson(Map<String, Object?> json) {
    final payload = _unwrapData(json);

    for (final scope in _scopes(payload)) {
      final source = _fromScope(scope);
      if (source != null) return source;
    }

    return null;
  }

  static Map<String, Object?> _unwrapData(
    Map<String, Object?> json,
  ) {
    final wrapped = _asMap(json['data']);
    return wrapped ?? json;
  }

  static List<Map<String, Object?>> _scopes(
    Map<String, Object?> json,
  ) {
    final scopes = <Map<String, Object?>>[json];

    for (final key in _nestedKeys) {
      final nested = _asMap(json[key]);
      if (nested != null) scopes.add(nested);
    }

    return scopes;
  }

  static VideoPlaybackSource? _fromScope(
    Map<String, Object?> json,
  ) {
    final provider = _provider(json);

    if (provider == null || _isYouTubeProvider(provider)) {
      for (final key in _youtubeIdKeys) {
        final raw = _string(json[key]);
        if (raw == null) continue;

        if (YouTubeVideoId.isValid(raw)) {
          return YouTubeVideoSource(raw);
        }

        final parsedFromUrl = YouTubeVideoId.parseUrl(raw);
        if (parsedFromUrl != null) {
          return YouTubeVideoSource(parsedFromUrl);
        }
      }
    }

    if (provider == null || _isYouTubeProvider(provider)) {
      for (final key in _ambiguousIdKeys) {
        final id = _string(json[key]);

        if (id != null && YouTubeVideoId.isValid(id)) {
          return YouTubeVideoSource(id);
        }
      }
    }

    for (final key in _streamUrlKeys) {
      final uri = _mediaUri(json[key]);
      if (uri != null) return ProtectedHlsVideoSource(uri);
    }

    for (final key in _genericUrlKeys) {
      final value = _string(json[key]);
      if (value == null) continue;

      final youtubeId = YouTubeVideoId.parseUrl(value);
      if (youtubeId != null) {
        return YouTubeVideoSource(youtubeId);
      }

      final uri = _mediaUri(value);
      if (uri != null) return ProtectedHlsVideoSource(uri);
    }

    return null;
  }

  static String? _provider(Map<String, Object?> json) {
    for (final key in _providerKeys) {
      final value = _string(json[key])?.toLowerCase();
      if (value != null) return value;
    }

    return null;
  }

  static bool _isYouTubeProvider(String provider) =>
      provider.contains('youtube') || provider == 'yt';

  static Uri? _mediaUri(Object? value) {
    final text = _string(value);
    if (text == null) return null;

    final uri = Uri.tryParse(text);

    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }

    return uri;
  }

  static String? _string(Object? value) {
    if (value is! String) return null;

    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  static Map<String, Object?>? _asMap(Object? value) {
    if (value is Map<String, Object?>) return value;

    if (value is Map) {
      return Map<String, Object?>.from(value);
    }

    return null;
  }
}
