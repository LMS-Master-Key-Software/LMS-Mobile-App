import 'package:cources/src/config/app_brand.dart';
import 'package:cources/src/imports/core_imports.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cources/src/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:cources/src/shared/wrappers/privacy_lifecycle_wrapper.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    Widget current = _buildMaterialApp(context);
    current = AppPlatformScope(
      style: AppPlatformStyle.adaptive,
      child: current,
    );
    return ScreenUtilWrapper(child: current);
  }

  Widget _buildMaterialApp(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state;
    final isDark = themeMode == ThemeMode.dark;
    return MaterialApp.router(
      title: AppBrand.displayName,
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(primaryColorHex: '#450E20'),
      darkTheme: buildDarkTheme(primaryColorHex: '#F0CA68'),
      themeMode: themeMode,
      routerConfig: appRouter,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      builder: (context, child) {
        Widget current = child!;
        current = SkeletonWrapper(child: current);
        current = SessionListenerWrapper(child: current);
        current = PrivacyLifecycleWrapper(child: current);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: _overlayStyle(isDark),
          child: current,
        );
      },
    );
  }

  SystemUiOverlayStyle _overlayStyle(bool isDark) {
    return (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
        .copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor:
          isDark ? AppBrandColors.darkSurfaceLowest : AppBrandColors.white,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    );
  }
}
