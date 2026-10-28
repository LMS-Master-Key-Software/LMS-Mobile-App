import 'package:cources/src/shared/widgets/ui/app/navigation/premium_floating_bottom_nav.dart';
import 'package:cources/src/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const labels = <String>[
    'Home',
    'My Level',
    'My Learning',
    'Discussions',
    'Profile',
  ];

  Widget harness({
    required int selectedIndex,
    required ValueChanged<int> onSelected,
    TextDirection direction = TextDirection.ltr,
  }) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: buildLightTheme(primaryColorHex: '#12304A'),
        home: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: PremiumFloatingBottomNav(
              selectedIndex: selectedIndex,
              labels: labels,
              onDestinationSelected: onSelected,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('renders five destinations and forwards taps', (tester) async {
    int? tapped;
    await tester.pumpWidget(
      harness(selectedIndex: 0, onSelected: (index) => tapped = index),
    );

    for (final label in labels) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('My Learning'));
    await tester.pump();

    expect(tapped, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('active circle and underline follow the selected tab',
      (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: buildLightTheme(primaryColorHex: '#12304A'),
          home: Scaffold(
            body: const SizedBox.expand(),
            bottomNavigationBar: StatefulBuilder(
              builder: (context, setState) => PremiumFloatingBottomNav(
                selectedIndex: selected,
                labels: labels,
                onDestinationSelected: (index) =>
                    setState(() => selected = index),
              ),
            ),
          ),
        ),
      ),
    );

    final primary =
        buildLightTheme(primaryColorHex: '#12304A').colorScheme.primary;
    expect(_circleDecoration(tester, 0).color, primary);
    expect(_indicatorWidth(tester, 0), 28);

    await tester.tap(find.text('Discussions'));
    await tester.pumpAndSettle();

    expect(_circleDecoration(tester, 3).color, primary);
    expect(_indicatorWidth(tester, 3), 28);
    expect(_circleDecoration(tester, 0).color, Colors.transparent);
    expect(_indicatorWidth(tester, 0), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits small screens, RTL and large text without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(
      tester.platformDispatcher.clearTextScaleFactorTestValue,
    );

    await tester.pumpWidget(
      harness(
        selectedIndex: 0,
        onSelected: (_) {},
        direction: TextDirection.rtl,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

BoxDecoration _circleDecoration(WidgetTester tester, int index) {
  final container = tester.widget<AnimatedContainer>(
    find.byKey(ValueKey<String>('premium_nav_circle_$index')),
  );
  return container.decoration! as BoxDecoration;
}

double _indicatorWidth(WidgetTester tester, int index) {
  return tester
      .getSize(find.byKey(ValueKey<String>('premium_nav_indicator_$index')))
      .width;
}
