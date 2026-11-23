import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Writes each captured frame into `docs/app_screenshots/<theme>/`.
/// The theme is taken from the `_light` / `_dark` suffix the test sets.
Future<void> main() async {
  final root = Directory('docs/app_screenshots');
  for (final theme in ['light', 'dark']) {
    await Directory('${root.path}/$theme').create(recursive: true);
  }
  await integrationDriver(
    onScreenshot: (name, bytes, [args]) async {
      // PNG magic number: a non-PNG means the surface was not converted.
      if (bytes.length < 8 ||
          bytes[0] != 137 ||
          bytes[1] != 80 ||
          bytes[2] != 78 ||
          bytes[3] != 71) {
        return false;
      }
      final theme = name.contains('_dark') ? 'dark' : 'light';
      await File('${root.path}/$theme/$name')
          .writeAsBytes(bytes, flush: true);
      return true;
    },
    writeResponseOnFailure: true,
  );
}
