import 'package:flutter/foundation.dart';

abstract final class VideoProviderConfig {
  static const _youtubeDemoFlag =
      bool.fromEnvironment('YOUTUBE_DEMO_ENABLED', defaultValue: false);
  static const _mockProviderFlag =
      bool.fromEnvironment('VIDEO_MOCK_PROVIDER_ENABLED', defaultValue: false);
  static const youtubeDemoVideoId =
      String.fromEnvironment('YOUTUBE_DEMO_VIDEO_ID');

  /// Origin reported to the YouTube IFrame API.
  ///
  /// The IFrame API validates that this value matches the origin of the page
  /// hosting the player, and rejects embeds whose referrer it cannot accept
  /// (YouTube error 153). On mobile the package serves the player HTML with
  /// this value as the WebView base URL, so it must be a real HTTPS origin —
  /// never an application id such as `https://com.example.cources`.
  ///
  /// When this resolves to `null` the package falls back to its own
  /// `youtube-nocookie.com` host, which YouTube always accepts.
  static const _originOverride =
      String.fromEnvironment('YOUTUBE_PLAYER_ORIGIN', defaultValue: '');

  static String? get youtubePlayerOrigin => normalizeOrigin(_originOverride);

  /// Accepts only an absolute `https` origin with a dotted host and no path,
  /// so a malformed override degrades to the package default instead of
  /// breaking playback.
  static String? normalizeOrigin(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        uri.scheme != 'https' ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !uri.host.contains('.') ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      return null;
    }
    return uri.origin;
  }

  static bool get youtubeDemoEnabled =>
      isProviderEnabled(_youtubeDemoFlag, debugBuild: kDebugMode);

  static bool get mockProviderEnabled =>
      isProviderEnabled(_mockProviderFlag, debugBuild: kDebugMode);

  static bool isProviderEnabled(bool flag, {required bool debugBuild}) =>
      flag && debugBuild;
}
