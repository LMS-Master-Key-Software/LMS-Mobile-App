import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Explicit source selection. Release builds never select local demo data.
enum ApiRuntimeMode { real, mock }

class ApiRuntime {
  const ApiRuntime({required this.mode, required this.baseUrl});

  final ApiRuntimeMode mode;
  final String baseUrl;

  factory ApiRuntime.fromEnvironment({
    Map<String, String>? values,
    bool? debugBuild,
  }) {
    final env = values ?? (dotenv.isInitialized ? dotenv.env : const {});
    final debug = debugBuild ?? kDebugMode;
    final requested = env['API_MODE']?.trim().toLowerCase();
    final mode = requested == 'mock' && debug
        ? ApiRuntimeMode.mock
        : requested == 'real' || !debug
            ? ApiRuntimeMode.real
            : ApiRuntimeMode.mock;
    return ApiRuntime(mode: mode, baseUrl: env['API_BASE_URL']?.trim() ?? '');
  }

  bool get isConfigured {
    final uri = Uri.tryParse(baseUrl);
    return mode == ApiRuntimeMode.real &&
        uri?.scheme == 'https' &&
        (uri?.host.isNotEmpty ?? false);
  }
}
