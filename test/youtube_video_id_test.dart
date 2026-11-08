import 'package:cources/src/features/dental/domain/youtube_video_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const videoId = 'AbCdEf_1234';

  test('parses supported YouTube watch, short, embed, and Shorts URLs', () {
    expect(
      YouTubeVideoId.parseUrl(
          'https://www.youtube.com/watch?v=$videoId&feature=share'),
      videoId,
    );
    expect(YouTubeVideoId.parseUrl('https://youtu.be/$videoId'), videoId);
    expect(
      YouTubeVideoId.parseUrl('https://www.youtube.com/embed/$videoId'),
      videoId,
    );
    expect(
      YouTubeVideoId.parseUrl('https://www.youtube.com/shorts/$videoId'),
      videoId,
    );
  });

  test('parses the real unlisted Shorts URL with tracking parameters', () {
    const realShort =
        'https://www.youtube.com/shorts/kdp_GVGwNB4?si=ZCf9fN2U1ZGgFAoJ';

    expect(YouTubeVideoId.parseUrl(realShort), 'kdp_GVGwNB4');
    expect(YouTubeVideoId.isValid('kdp_GVGwNB4'), isTrue);
  });

  test('rejects invalid IDs, unsupported URLs, and ambiguous parameters', () {
    for (final url in [
      'http://www.youtube.com/watch?v=$videoId',
      'https://youtube.com.evil.test/watch?v=$videoId',
      'https://www.youtube.com.evil.test/watch?v=$videoId',
      'https://www.youtube.com/watch?v=$videoId&v=OtherId0001',
      'https://www.youtube.com/playlist?list=$videoId',
      'https://www.youtube.com/embed/short',
      'https://user@www.youtube.com/watch?v=$videoId',
      'https://youtu.be/$videoId/extra',
      'https://youtu.be/not_valid',
    ]) {
      expect(YouTubeVideoId.parseUrl(url), isNull, reason: url);
    }

    expect(YouTubeVideoId.isValid(videoId), isTrue);
    expect(YouTubeVideoId.isValid('too-short'), isFalse);
    expect(YouTubeVideoId.isValid('abcdefghij/'), isFalse);
  });
}
