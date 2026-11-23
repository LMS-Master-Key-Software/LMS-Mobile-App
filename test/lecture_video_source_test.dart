import 'package:cources/src/features/dental/domain/lecture_video.dart';
import 'package:cources/src/services/api/academy_dto.dart';
import 'package:cources/src/services/api/lecture_video_source.dart';
import 'package:flutter_test/flutter_test.dart';

/// The API returns the video with the lecture: there is no
/// playback-authorization endpoint. The published OpenAPI document does not
/// describe the lecture body, so the parser accepts the field names a Laravel
/// resource realistically uses. These tests pin every shape it accepts.
void main() {
  String? youtubeId(Map<String, Object?> json) =>
      switch (LectureVideoSource.fromJson(json)) {
        YouTubeVideoSource(:final videoId) => videoId,
        _ => null,
      };

  Uri? mediaUri(Map<String, Object?> json) =>
      switch (LectureVideoSource.fromJson(json)) {
        ProtectedHlsVideoSource(:final manifestUri) => manifestUri,
        _ => null,
      };

  group('YouTube ids', () {
    test('reads the unambiguous id fields', () {
      expect(youtubeId({'youtube_id': 'kdp_GVGwNB4'}), 'kdp_GVGwNB4');
      expect(youtubeId({'youtube_video_id': 'kdp_GVGwNB4'}), 'kdp_GVGwNB4');
      expect(youtubeId({'yt_id': 'kdp_GVGwNB4'}), 'kdp_GVGwNB4');
    });

    test('reads a bare video_id when nothing contradicts YouTube', () {
      expect(youtubeId({'video_id': 'kdp_GVGwNB4'}), 'kdp_GVGwNB4');
      expect(
        youtubeId({'video_provider': 'youtube', 'video_id': 'kdp_GVGwNB4'}),
        'kdp_GVGwNB4',
      );
    });

    test('ignores a numeric database id in video_id', () {
      expect(LectureVideoSource.fromJson({'video_id': 42}), isNull);
      expect(LectureVideoSource.fromJson({'video_id': '42'}), isNull);
    });

    test('ignores video_id when the provider names a direct stream', () {
      expect(
        LectureVideoSource.fromJson({
          'video_provider': 'protected_hls',
          'video_id': 'elevenchars',
        }),
        isNull,
      );
    });

    test('rejects a malformed YouTube id instead of guessing', () {
      expect(LectureVideoSource.fromJson({'youtube_id': 'not-valid'}), isNull);
      expect(LectureVideoSource.fromJson({'youtube_id': ''}), isNull);
    });
  });

  group('URLs', () {
    test('extracts the id from every YouTube link shape', () {
      for (final url in [
        'https://www.youtube.com/watch?v=kdp_GVGwNB4',
        'https://youtu.be/kdp_GVGwNB4',
        'https://www.youtube.com/embed/kdp_GVGwNB4',
        'https://www.youtube.com/shorts/kdp_GVGwNB4',
      ]) {
        expect(youtubeId({'video_url': url}), 'kdp_GVGwNB4', reason: url);
      }
    });

    test('reads a YouTube link from youtube_url', () {
      expect(
        youtubeId({'youtube_url': 'https://youtu.be/kdp_GVGwNB4'}),
        'kdp_GVGwNB4',
      );
    });

    test('plays an explicit stream URL directly', () {
      for (final key in [
        'hls_url',
        'manifest_url',
        'stream_url',
        'playback_url',
      ]) {
        expect(
          mediaUri({key: 'https://media.example.test/lecture.m3u8'})?.path,
          '/lecture.m3u8',
          reason: key,
        );
      }
    });

    test('plays a progressive file URL directly', () {
      expect(
        mediaUri({'video_url': 'https://media.example.test/lecture.mp4'})
            ?.scheme,
        'https',
      );
    });

    test('accepts http so the player reports a real failure', () {
      expect(
        mediaUri({'video_url': 'http://media.example.test/lecture.mp4'})
            ?.scheme,
        'http',
      );
    });

    test('rejects a value that is not a usable URL', () {
      expect(LectureVideoSource.fromJson({'video_url': 'not a url'}), isNull);
      expect(LectureVideoSource.fromJson({'video_url': '   '}), isNull);
      expect(
        LectureVideoSource.fromJson({'video_url': 'file:///etc/passwd'}),
        isNull,
      );
    });
  });

  group('nesting', () {
    test('finds the video inside a nested object', () {
      for (final key in [
        'video',
        'media',
        'playback',
        'video_data',
        'lecture_video',
      ]) {
        expect(
          youtubeId({
            key: {'youtube_id': 'kdp_GVGwNB4'}
          }),
          'kdp_GVGwNB4',
          reason: key,
        );
      }
    });

    test('prefers the lecture object over a nested one', () {
      expect(
        youtubeId({
          'youtube_id': 'kdp_GVGwNB4',
          'video': {'youtube_id': 'AbCdEf_1234'},
        }),
        'kdp_GVGwNB4',
      );
    });
  });

  group('LectureSummaryDto integration', () {
    Map<String, Object?> lecture(Map<String, Object?> extra) => {
          'id': 42,
          'title': 'Oral anatomy',
          'duration_seconds': 600,
          ...extra,
        };

    test('exposes the video parsed from the lecture payload', () {
      final dto = LectureSummaryDto.fromJson(
        lecture({'youtube_id': 'kdp_GVGwNB4'}),
      );
      expect(dto.video, isA<YouTubeVideoSource>());
      expect((dto.video! as YouTubeVideoSource).videoId, 'kdp_GVGwNB4');
      expect(dto.hasVideo, isTrue);
    });

    test('a resolved video overrides a missing has_video flag', () {
      final dto = LectureSummaryDto.fromJson(
        lecture({'has_video': false, 'video_url': 'https://m.test/a.m3u8'}),
      );
      // The video is the stronger signal: the server sent one.
      expect(dto.video, isA<ProtectedHlsVideoSource>());
      expect(dto.hasVideo, isTrue);
    });

    test('a lecture with no video fields parses with video == null', () {
      final dto = LectureSummaryDto.fromJson(lecture({}));
      expect(dto.video, isNull);
      // `has_video` absent still defaults to true so the list UI is unchanged.
      expect(dto.hasVideo, isTrue);
    });

    test('has_video false with no video marks the lecture as videoless', () {
      final dto = LectureSummaryDto.fromJson(lecture({'has_video': false}));
      expect(dto.video, isNull);
      expect(dto.hasVideo, isFalse);
    });

    test('a malformed video field never breaks the lecture', () {
      final dto = LectureSummaryDto.fromJson(
        lecture({'youtube_id': 'bad', 'video_url': 12345}),
      );
      expect(dto.video, isNull);
      expect(dto.title, 'Oral anatomy');
    });
  });
}
