import 'package:cources/src/config/app_brand.dart';
import 'package:cources/src/imports/core_imports.dart';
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
    return MaterialApp.router(
      title: AppBrand.displayName,
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(primaryColorHex: '#450E20'),
      // Kept for reference but never selected: the product is light-only.
      darkTheme: buildDarkTheme(primaryColorHex: '#F0CA68'),
      themeMode: ThemeMode.light,
      routerConfig: appRouter,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      builder: (context, child) {
        Widget current = child!;
        current = SkeletonWrapper(child: current);
        current = SessionListenerWrapper(child: current);
        current = PrivacyLifecycleWrapper(child: current);
        return current;
      },
    );
  }
}
