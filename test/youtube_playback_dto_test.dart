import 'package:cources/src/features/dental/domain/lecture_video.dart';
import 'package:cources/src/services/api/api_dto.dart';
import 'package:cources/src/utils/failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses a YouTube playback descriptor with the real Shorts ID', () {
    final dto = ApiPlaybackDto.fromJson({
      'expires_at':
          DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
      'resume_seconds': 0,
      'provider': {
        'type': 'youtube',
        'video_id': 'kdp_GVGwNB4',
      },
    });

    final source = dto.authorization.source;
    expect(source, isA<YouTubeVideoSource>());
    expect((source as YouTubeVideoSource).videoId, 'kdp_GVGwNB4');
  });

  test('supports the legacy YouTube provider string shape', () {
    final dto = ApiPlaybackDto.fromJson({
      'expires_at':
          DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
      'resume_seconds': 0,
      'provider': 'youtube',
      'video_id': 'kdp_GVGwNB4',
    });

    expect(
      (dto.authorization.source as YouTubeVideoSource).videoId,
      'kdp_GVGwNB4',
    );
  });

  test('rejects malformed YouTube IDs from the API', () {
    expect(
      () => ApiPlaybackDto.fromJson({
        'expires_at':
            DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
        'resume_seconds': 0,
        'provider': {
          'type': 'youtube',
          'video_id': 'not-valid',
        },
      }),
      throwsA(isA<ServerFailure>()),
    );
  });
}
