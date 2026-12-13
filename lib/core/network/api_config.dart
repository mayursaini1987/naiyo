/// Environment-aware network configuration for the NAIYO PHP API.
abstract final class ApiConfig {
  static const String _envBaseUrl = String.fromEnvironment(
    'NAIYO_API_BASE_URL',
  );

  static const Duration requestTimeout = Duration(seconds: 15);

  static const String defaultBaseUrl =
      'https://naiyyo.sainigirlshosteljbp.site/api';

  /// Base URL pointing to the `naiyo_backend/api` directory.
  ///
  /// Override at build/run time via `--dart-define=NAIYO_API_BASE_URL=http://...`.
  static String get baseUrl {
    final configured = _envBaseUrl.trim();
    final target = configured.isNotEmpty ? configured : defaultBaseUrl;
    return target.endsWith('/')
        ? target.substring(0, target.length - 1)
        : target;
  }
}
