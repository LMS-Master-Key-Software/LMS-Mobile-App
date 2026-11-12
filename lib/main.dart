import 'dart:async';
import 'dart:ui' as ui;
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'src/imports/core_imports.dart';
import 'src/imports/packages_imports.dart';
import 'src/app.dart';
import 'src/features/settings/data/theme_preferences.dart';
import 'src/features/dental/presentation/widgets/lecture_player_presentation.dart';

Future<void> main() async {
  await runZonedGuarded(_bootstrap, (error, stackTrace) {
    AppLogger.error(
      'Unhandled asynchronous error',
      error: error,
      stackTrace: stackTrace,
      category: LogCategory.app,
    );
  });
}

Future<void> _bootstrap() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // The application is portrait-only; the lecture player lifts this while it
  // is mounted so the video can follow the device orientation.
  await SystemChrome.setPreferredOrientations(
    LecturePlayerPresentation.appDefault,
  );

  FlutterError.onError = (details) {
    AppLogger.error(
      'Flutter framework error',
      error: details.exception,
      stackTrace: details.stack ?? StackTrace.current,
      category: LogCategory.app,
      context: {'library': details.library ?? 'unknown'},
    );
    FlutterError.presentError(details);
  };

  ui.PlatformDispatcher.instance.onError = (error, stackTrace) {
    AppLogger.error(
      'Unhandled platform error',
      error: error,
      stackTrace: stackTrace,
      category: LogCategory.app,
    );
    return false;
  };

  AppLogger.info('Application bootstrap started', category: LogCategory.app);

  await EasyLocalization.ensureInitialized();
  final initialThemeMode = await const ThemePreferences().load();
  await dotenv.load(fileName: '.env', isOptional: true);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppLogger.success(
      'Firebase initialized successfully',
      category: LogCategory.backend,
    );
  } catch (error, stackTrace) {
    AppLogger.error(
      'Firebase initialization failed',
      error: error,
      stackTrace: stackTrace,
      category: LogCategory.backend,
    );
  }

  await AppConfig.init();
  AppLogger.success(
    'Application configuration initialized',
    category: LogCategory.backend,
  );

  try {
    await InstallationSecretService.instance.getSecret();
    AppLogger.success(
      'Installation secret ready',
      category: LogCategory.app,
    );
  } catch (error, stackTrace) {
    AppLogger.error(
      'Installation secret initialization failed',
      error: error,
      stackTrace: stackTrace,
      category: LogCategory.app,
    );
  }

  runApp(
    LocalizationWrapper(
      child: StateWrapper(
        initialThemeMode: initialThemeMode,
        child: const App(),
      ),
    ),
  );

  AppLogger.success('Application started', category: LogCategory.app);
}
