import 'package:flutter/foundation.dart';

/// Environment and platform-aware network configuration for the NAIYO PHP API.
abstract final class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment(
    'NAIYO_API_BASE_URL',
  );

  static const Duration requestTimeout = Duration(seconds: 15);

  /// Base URL pointing to the `naiyo_backend/api` directory.
  ///
  /// Override at build/run time via `--dart-define=NAIYO_API_BASE_URL=http://...`.
  static String get baseUrl {
    final configured = _envBaseUrl.trim();
    if (configured.isNotEmpty) {
      return configured.endsWith('/')
          ? configured.substring(0, configured.length - 1)
          : configured;
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2/naiyo_backend/api';
    }
    return 'http://localhost/naiyo_backend/api';
  }
}
