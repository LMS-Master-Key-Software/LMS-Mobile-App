import 'dart:ui' show SemanticsAction;

import 'package:cources/src/shared/widgets/ui/app/actions/app_button.dart';
import 'package:cources/src/theme/color_schemes.dart';
import 'package:cources/src/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('light theme exposes the clinical palette and semantic colors', () {
    final theme = buildLightTheme(primaryColorHex: '#12304A');
    final colors = theme.extension<AppColorsExtension>()!;

    expect(theme.colorScheme.primary, const Color(0xFF12304A));
    expect(theme.colorScheme.secondary, const Color(0xFF087F8C));
    expect(theme.colorScheme.tertiary, const Color(0xFF946100));
    expect(colors.focus, const Color(0xFF087F8C));
    expect(colors.skeleton, const Color(0xFFE8EEF2));
    expect(theme.textTheme.bodyMedium!.letterSpacing, isNull);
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
