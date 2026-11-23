import 'package:cources/src/features/dental/presentation/widgets/lecture_player_presentation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records the orientation sets the player asks the platform for.
///
/// The fullscreen exit bug was invisible in the widget tree: the orientation
/// request is the whole behaviour, so the system channel is what gets
/// asserted on.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<List<String>> orientationCalls;
  late List<String> uiModeCalls;

  setUp(() {
    orientationCalls = [];
    uiModeCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      switch (call.method) {
        case 'SystemChrome.setPreferredOrientations':
          orientationCalls.add(List<String>.from(call.arguments as List));
        case 'SystemChrome.setEnabledSystemUIMode':
          uiModeCalls.add('${call.arguments}');
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  const portrait = 'DeviceOrientation.portraitUp';
  const landscapeLeft = 'DeviceOrientation.landscapeLeft';
  const landscapeRight = 'DeviceOrientation.landscapeRight';

  test('inline playback allows rotation and keeps the system bars', () async {
    await LecturePlayerPresentation.allowRotation();

    expect(orientationCalls.single,
        [portrait, landscapeLeft, landscapeRight]);
    expect(uiModeCalls.single, contains('edgeToEdge'));
  });

  test('the fullscreen button forces landscape only', () async {
    await LecturePlayerPresentation.enterLockedFullscreen();

    expect(orientationCalls.single, [landscapeLeft, landscapeRight]);
    expect(uiModeCalls.single, contains('immersiveSticky'));
  });

  test('rotating into fullscreen keeps portrait available', () async {
    // Otherwise rotating the device back could never leave fullscreen.
    await LecturePlayerPresentation.enterRotatedFullscreen();

    expect(orientationCalls.single,
        [portrait, landscapeLeft, landscapeRight]);
    expect(uiModeCalls.single, contains('immersiveSticky'));
  });

  group('leaving a button-initiated fullscreen', () {
    test('pins portrait first, then restores rotation', () async {
      // The regression: widening the orientation set on its own left the app
      // in landscape, because landscape was still allowed so the platform
      // never re-evaluated — and the package then re-entered fullscreen on
      // the next frame. Portrait has to be requested on its own first.
      await LecturePlayerPresentation.exitLockedFullscreen();

      expect(orientationCalls, hasLength(2));
      expect(orientationCalls.first, [portrait],
          reason: 'portrait must be pinned alone to force the rotation');
      expect(orientationCalls.last, [portrait, landscapeLeft, landscapeRight],
          reason: 'rotation must be re-enabled afterwards');
      expect(uiModeCalls, everyElement(contains('edgeToEdge')),
          reason: 'the system bars come back when fullscreen ends');
    });

    test('completes even when the view never reports portrait', () async {
      // In the test harness the view is square-ish, so `isLandscape` is false
      // and the wait returns immediately. The call must still finish rather
      // than hang on a device that refuses to rotate.
      await LecturePlayerPresentation.exitLockedFullscreen()
          .timeout(const Duration(seconds: 5));

      expect(orientationCalls.last, [portrait, landscapeLeft, landscapeRight]);
    });
  });

  test('closing the player restores the app-wide portrait lock', () async {
    await LecturePlayerPresentation.restoreAppDefault();

    expect(orientationCalls.single, [portrait]);
    expect(LecturePlayerPresentation.appDefault,
        [DeviceOrientation.portraitUp]);
  });

  test('a platform refusal is logged, not thrown', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      throw PlatformException(code: 'unavailable');
    });

    // A rotation the OS rejects must never take the player down with it.
    await expectLater(
      LecturePlayerPresentation.enterLockedFullscreen(),
      completes,
    );
  });
}
