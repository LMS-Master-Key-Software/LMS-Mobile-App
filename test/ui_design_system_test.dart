import 'dart:ui' show SemanticsAction;

import 'package:cources/src/shared/widgets/ui/app/actions/app_button.dart';
import 'package:cources/src/theme/color_schemes.dart';
import 'package:cources/src/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('light theme exposes the Master Key Academy brand palette', () {
    final theme = buildLightTheme(primaryColorHex: '#450E20');
    final colors = theme.extension<AppColorsExtension>()!;

    expect(theme.colorScheme.primary, const Color(0xFF450E20));
    expect(theme.colorScheme.secondary, const Color(0xFFC9A24A));
    expect(theme.colorScheme.tertiary, const Color(0xFF8A3B55));
    expect(theme.colorScheme.surface, const Color(0xFFFFFFFF));
    expect(theme.colorScheme.surfaceContainer, const Color(0xFFFFF8E8));
    expect(colors.gold, const Color(0xFFF0CA68));
    expect(colors.focus, const Color(0xFF6E1B35));
    expect(colors.skeleton, const Color(0xFFF7EFDF));
    expect(theme.textTheme.bodyMedium!.letterSpacing, isNull);
  });

  test('dark theme keeps gold accents on burgundy-tinted surfaces', () {
    final theme = buildDarkTheme(primaryColorHex: '#F0CA68');
    final colors = theme.extension<AppColorsExtension>()!;

    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.primary, const Color(0xFFF0CA68));
    expect(theme.colorScheme.onPrimary, const Color(0xFF320914));
    expect(theme.colorScheme.surface, const Color(0xFF1A1214));
    expect(colors.gold, const Color(0xFFF0CA68));
    expect(colors.skeleton, const Color(0xFF332126));
  });

  testWidgets('button has a readable accessible action at large text scale',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    var pressed = false;
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: buildLightTheme(primaryColorHex: '#12304A'),
          home: Scaffold(
            body: Center(
              child: AppButton(
                label: 'Save profile',
                onPressed: () => pressed = true,
                isFullWidth: true,
              ),
            ),
          ),
        ),
      ),
    );

    final button = find.bySemanticsLabel('Save profile');
    expect(button, findsOneWidget);
    final semanticData = tester.getSemantics(button).getSemanticsData();
    expect(semanticData.hasAction(SemanticsAction.tap), isTrue);
    expect(tester.getSize(find.byType(TextButton)).height, greaterThan(48));

    await tester.tap(find.text('Save profile'));
    semantics.dispose();
    expect(pressed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
