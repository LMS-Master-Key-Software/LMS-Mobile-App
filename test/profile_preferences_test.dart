import 'dart:convert';
import 'dart:io';

import 'package:cources/src/features/profile/presentation/widgets/profile_preferences_section.dart';
import 'package:cources/src/features/settings/data/theme_preferences.dart';
import 'package:cources/src/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:cources/src/imports/imports.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('theme defaults to light, persists, and restores dark', () async {
    SharedPreferences.setMockInitialValues({});
    const preferences = ThemePreferences();

    expect(await preferences.load(), ThemeMode.light);

    final cubit = ThemeCubit(initialThemeMode: await preferences.load());
    addTearDown(cubit.close);

    await cubit.setDarkMode(true);
    expect(cubit.state, ThemeMode.dark);
    expect(await preferences.load(), ThemeMode.dark);

    final restored = ThemeCubit(initialThemeMode: await preferences.load());
    addTearDown(restored.close);
    expect(restored.state, ThemeMode.dark);

    await restored.setDarkMode(false);
    expect(await preferences.load(), ThemeMode.light);
  });

  test('system theme is coerced to light', () {
    final cubit = ThemeCubit(initialThemeMode: ThemeMode.system);
    addTearDown(cubit.close);

    expect(cubit.state, ThemeMode.light);
  });

  test('translation files contain the preferences labels', () async {
    for (final language in ['en', 'ar']) {
      final content =
          await File('assets/translations/$language.json').readAsString();
      final preferences = (jsonDecode(content) as Map<String, dynamic>)
          .cast<String, dynamic>()['preferences'] as Map<String, dynamic>;
      for (final key in [
        'title',
        'darkMode',
        'on',
        'off',
        'language',
      ]) {
        expect(preferences[key], isA<String>(), reason: '$language.$key');
        expect(preferences[key], isNotEmpty, reason: '$language.$key');
      }
    }
  });

  testWidgets('preferences default to English and light on first launch',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    const preferences = ThemePreferences();
    final cubit = ThemeCubit(initialThemeMode: await preferences.load());
    addTearDown(cubit.close);

    await _pumpHost(tester, cubit);

    final section = find.byType(ProfilePreferencesSection);
    expect(Theme.of(tester.element(section)).brightness, Brightness.light);
    expect(Directionality.of(tester.element(section)), TextDirection.ltr);
    expect(find.text('Preferences'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
  });

  testWidgets('whole rows toggle at large text sizes without overflow',
      (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    const preferences = ThemePreferences();
    final cubit = ThemeCubit(initialThemeMode: await preferences.load());
    addTearDown(cubit.close);

    await _pumpHost(tester, cubit);

    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    expect(cubit.isDark, isTrue);
    expect(find.text('On'), findsOneWidget);

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
        Directionality.of(tester.element(
          find.byType(ProfilePreferencesSection),
        )),
        TextDirection.rtl);
  });

  testWidgets('dark switch and Arabic selection update and persist',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    const preferences = ThemePreferences();
    final cubit = ThemeCubit(initialThemeMode: await preferences.load());
    addTearDown(cubit.close);

    await _pumpHost(tester, cubit);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    final section = find.byType(ProfilePreferencesSection);
    expect(Theme.of(tester.element(section)).brightness, Brightness.dark);
    expect(find.text('On'), findsOneWidget);
    expect(await preferences.load(), ThemeMode.dark);

    await tester.tap(find.text('ع'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(Directionality.of(tester.element(section)), TextDirection.rtl);
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
    final stored = await SharedPreferences.getInstance();
    expect(stored.getString('locale'), 'ar');

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(Directionality.of(tester.element(section)), TextDirection.ltr);
    expect(stored.getString('locale'), 'en');
  });

  testWidgets('saved Arabic and dark preferences restore', (tester) async {
    SharedPreferences.setMockInitialValues({
      ThemePreferences.themeKey: 'dark',
      'locale': 'ar',
    });
    await EasyLocalization.ensureInitialized();
    const preferences = ThemePreferences();
    final cubit = ThemeCubit(initialThemeMode: await preferences.load());
    addTearDown(cubit.close);

    await _pumpHost(tester, cubit);

    final section = find.byType(ProfilePreferencesSection);
    expect(Theme.of(tester.element(section)).brightness, Brightness.dark);
    expect(Directionality.of(tester.element(section)), TextDirection.rtl);
    expect(find.text('التفضيلات'), findsOneWidget);
    expect(find.text('العربية'), findsOneWidget);
  });
}

Future<void> _pumpHost(WidgetTester tester, ThemeCubit cubit) async {
  await tester.pumpWidget(_host(cubit));
  await tester.pumpAndSettle();
}

Widget _host(ThemeCubit cubit) {
  return ScreenUtilWrapper(
    key: UniqueKey(),
    child: EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      startLocale: const Locale('en'),
      fallbackLocale: const Locale('en'),
      saveLocale: true,
      assetLoader: const _TestAssetLoader(),
      child: BlocProvider<ThemeCubit>.value(
        value: cubit,
        child: const AppPlatformScope(
          style: AppPlatformStyle.material,
          child: _ThemeHost(),
        ),
      ),
    ),
  );
}

class _ThemeHost extends StatelessWidget {
  const _ThemeHost();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: buildLightTheme(primaryColorHex: '#450E20'),
      darkTheme: buildDarkTheme(primaryColorHex: '#F0CA68'),
      themeMode: context.watch<ThemeCubit>().state,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.pagePadding),
          child: const ProfilePreferencesSection(),
        ),
      ),
    );
  }
}

class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader();

  static const _en = {
    'preferences': {
      'title': 'Preferences',
      'darkMode': 'Dark mode',
      'on': 'On',
      'off': 'Off',
      'language': 'Language',
    },
  };

  static const _ar = {
    'preferences': {
      'title': 'التفضيلات',
      'darkMode': 'الوضع الليلي',
      'on': 'مفعّل',
      'off': 'غير مفعّل',
      'language': 'اللغة',
    },
  };

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) {
    return Future.value(locale.languageCode == 'ar' ? _ar : _en);
  }
}
