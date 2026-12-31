/// Build-time configuration injected via `--dart-define`.
/// Never place secret API keys, service account JSON, or signing passwords here.
abstract final class AppConfig {
  static const String appName = 'HAIBUL AI';
  static const String appVersion = '2.0.0';
  static const String applicationId = 'com.haibul.haibul_ai';

  /// HTTPS backend proxy URL, e.g. `https://api.yourdomain.com`.
  /// Empty by default so the app runs honestly in local-only mode without fake replies.
  static const String apiBaseUrl = String.fromEnvironment(
    'HAIBUL_API_BASE_URL',
    defaultValue: '',
  );

  /// Configurable Google Play Billing subscription product IDs.
  static const String proMonthlyProductId = String.fromEnvironment(
    'PLAY_PRO_MONTHLY_ID',
    defaultValue: 'haibul_pro_monthly',
  );
  static const String proYearlyProductId = String.fromEnvironment(
    'PLAY_PRO_YEARLY_ID',
    defaultValue: 'haibul_pro_yearly',
  );
  static const String premiumMonthlyProductId = String.fromEnvironment(
    'PLAY_PREMIUM_MONTHLY_ID',
    defaultValue: 'haibul_premium_monthly',
  );
  static const String premiumYearlyProductId = String.fromEnvironment(
    'PLAY_PREMIUM_YEARLY_ID',
    defaultValue: 'haibul_premium_yearly',
  );

  /// Public privacy policy & support links (configurable for Play Console).
  static const String privacyPolicyUrl = String.fromEnvironment(
    'HAIBUL_PRIVACY_URL',
    defaultValue:
        'https://github.com/socialmediahandling0-ctrl/haibul-ai-liquid-glass/blob/main/docs/PRIVACY_POLICY.md',
  );

  static bool get hasBackendConfigured => normalizedApiBaseUrl != null;

  /// Enforces HTTPS/TLS for all non-local hosts.
  static String? get normalizedApiBaseUrl {
    final raw = apiBaseUrl.trim();
    if (raw.isEmpty) return null;
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return null;
    final isLocal = uri.host == 'localhost' || uri.host == '127.0.0.1';
    if (uri.scheme != 'https' && !(isLocal && uri.scheme == 'http')) {
      return null;
    }
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  /// Validates an arbitrary URL entered in documentation or runtime checks.
  static bool isSecureEndpoint(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return false;
    final isLocal = uri.host == 'localhost' || uri.host == '127.0.0.1';
    return uri.scheme == 'https' || (isLocal && uri.scheme == 'http');
  }
}
