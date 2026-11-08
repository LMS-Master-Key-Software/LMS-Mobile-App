abstract final class YouTubeVideoId {
  static final RegExp _idPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');
  static const Set<String> _youtubeHosts = {
    'youtube.com',
    'www.youtube.com',
    'm.youtube.com',
  };

  static bool isValid(String value) => _idPattern.hasMatch(value);

  static String? parseUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        uri.scheme != 'https' ||
        !uri.hasAuthority ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort) {
      return null;
    }

    final host = uri.host.toLowerCase();
    String? videoId;
    if (host == 'youtu.be') {
      if (uri.pathSegments.length == 1) videoId = uri.pathSegments.single;
    } else if (_youtubeHosts.contains(host)) {
      final segments = uri.pathSegments;
      if (segments.length == 1 && segments.single == 'watch') {
        final values = uri.queryParametersAll['v'];
        if (values?.length == 1) videoId = values!.single;
      } else if (segments.length == 2 &&
          (segments.first == 'embed' || segments.first == 'shorts')) {
        videoId = segments.last;
      }
    }

    return videoId != null && isValid(videoId) ? videoId : null;
  }
}
