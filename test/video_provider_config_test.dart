import 'package:cources/src/features/dental/domain/video_provider_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('provider demo flags cannot enable a provider in release builds', () {
    expect(
      VideoProviderConfig.isProviderEnabled(true, debugBuild: false),
      isFalse,
    );
    expect(
      VideoProviderConfig.isProviderEnabled(false, debugBuild: true),
      isFalse,
    );
    expect(
      VideoProviderConfig.isProviderEnabled(true, debugBuild: true),
      isTrue,
    );
  });
}
