import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';
import '../models/assistant_profile.dart';
import '../models/subscription_plan.dart';
import '../models/user_account.dart';

class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
  });

  final String code;
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Real HTTPS backend client supporting auth, health checks, SSE AI streaming,
/// and server-authoritative Play Billing verification.
/// Never invents API keys or fabricates responses when disconnected.
class HaibulApiClient {
  HaibulApiClient({http.Client? httpClient})
      : _client = httpClient ?? http.Client();

  final http.Client _client;

  String? get baseUrl => AppConfig.normalizedApiBaseUrl;
  bool get isConfigured => baseUrl != null;

  Uri _uri(String path) {
    final root = baseUrl;
    if (root == null) {
      throw const ApiException(
        code: 'backend_not_configured',
        message:
            'No HTTPS backend URL configured. Provide --dart-define=HAIBUL_API_BASE_URL=https://... at build time.',
      );
    }
    return Uri.parse('$root$path');
  }

  Map<String, String> _headers({String? token}) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  Future<Map<String, dynamic>> _parseResponse(http.Response res) async {
    Map<String, dynamic> body = const {};
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) body = decoded;
    } catch (_) {
      body = const {};
    }
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return body;
    }
    throw ApiException(
      code: body['error'] as String? ?? 'http_${res.statusCode}',
      message: body['message'] as String? ??
          'Request failed with status ${res.statusCode}.',
      statusCode: res.statusCode,
    );
  }

  Future<BackendHealth> checkHealth() async {
    if (!isConfigured) return BackendHealth.disconnected;
    try {
      final res = await _client
          .get(_uri('/health'), headers: _headers())
          .timeout(const Duration(seconds: 6));
      final body = await _parseResponse(res);
      final caps = (body['capabilities'] as Map?)?.cast<String, dynamic>() ??
          const {};
      return BackendHealth(
        online: body['status'] == 'ok',
        aiProviderConfigured: caps['aiProviderConfigured'] == true,
        googleSignInConfigured: caps['googleSignInConfigured'] == true,
        playBillingConfigured: caps['playBillingConfigured'] == true,
        playIntegrityConfigured: caps['playIntegrityConfigured'] == true,
      );
    } on ApiException catch (e) {
      return BackendHealth(
        online: false,
        aiProviderConfigured: false,
        googleSignInConfigured: false,
        playBillingConfigured: false,
        playIntegrityConfigured: false,
        errorMessage: e.message,
      );
    } catch (_) {
      return const BackendHealth(
        online: false,
        aiProviderConfigured: false,
        googleSignInConfigured: false,
        playBillingConfigured: false,
        playIntegrityConfigured: false,
        errorMessage: 'Unable to reach backend server.',
      );
    }
  }

  Future<({String token, UserProfile user})> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final res = await _client
        .post(
          _uri('/v1/auth/register'),
          headers: _headers(),
          body: jsonEncode({
            'email': email.trim(),
            'password': password,
            'displayName': displayName.trim(),
          }),
        )
        .timeout(const Duration(seconds: 12));
    final body = await _parseResponse(res);
    return (
      token: body['token'] as String,
      user: UserProfile.fromJson(body['user'] as Map<String, dynamic>),
    );
  }

  Future<({String token, UserProfile user})> login({
    required String email,
    required String password,
  }) async {
    final res = await _client
        .post(
          _uri('/v1/auth/login'),
          headers: _headers(),
          body: jsonEncode({'email': email.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 12));
    final body = await _parseResponse(res);
    return (
      token: body['token'] as String,
      user: UserProfile.fromJson(body['user'] as Map<String, dynamic>),
    );
  }

  Future<void> requestPasswordReset(String email) async {
    final res = await _client
        .post(
          _uri('/v1/auth/password-reset'),
          headers: _headers(),
          body: jsonEncode({'email': email.trim()}),
        )
        .timeout(const Duration(seconds: 12));
    await _parseResponse(res);
  }

  Future<UserProfile> fetchProfile(String token) async {
    final res = await _client
        .get(_uri('/v1/auth/me'), headers: _headers(token: token))
        .timeout(const Duration(seconds: 10));
    final body = await _parseResponse(res);
    return UserProfile.fromJson(body['user'] as Map<String, dynamic>);
  }

  Future<UserProfile> updateDisplayName(String token, String name) async {
    final res = await _client
        .patch(
          _uri('/v1/auth/me'),
          headers: _headers(token: token),
          body: jsonEncode({'displayName': name.trim()}),
        )
        .timeout(const Duration(seconds: 10));
    final body = await _parseResponse(res);
    return UserProfile.fromJson(body['user'] as Map<String, dynamic>);
  }

  Future<void> logout(String token) async {
    try {
      await _client
          .post(_uri('/v1/auth/logout'), headers: _headers(token: token))
          .timeout(const Duration(seconds: 6));
    } catch (_) {
      // Local token is still cleared even if offline.
    }
  }

  Future<void> deleteAccount(String token) async {
    final res = await _client
        .delete(_uri('/v1/auth/me'), headers: _headers(token: token))
        .timeout(const Duration(seconds: 12));
    await _parseResponse(res);
  }

  Future<EntitlementSnapshot> fetchBillingStatus(String token) async {
    final res = await _client
        .get(_uri('/v1/billing/status'), headers: _headers(token: token))
        .timeout(const Duration(seconds: 10));
    final body = await _parseResponse(res);
    return EntitlementSnapshot(
      tier: SubscriptionTier.fromKey(body['tier'] as String?),
      dailyUsage: (body['dailyUsage'] as num?)?.toInt() ?? 0,
      dailyLimit: (body['dailyLimit'] as num?)?.toInt() ?? 0,
      playBillingConfigured: body['playBillingConfigured'] == true,
      verifiedByServer: true,
    );
  }

  Future<void> verifyPurchaseToken({
    required String token,
    required String productId,
    required String purchaseToken,
  }) async {
    final res = await _client
        .post(
          _uri('/v1/billing/verify'),
          headers: _headers(token: token),
          body: jsonEncode({
            'productId': productId,
            'purchaseToken': purchaseToken,
          }),
        )
        .timeout(const Duration(seconds: 15));
    await _parseResponse(res);
  }

  /// Streams Server-Sent Events delta tokens from the configured AI proxy backend.
  Stream<String> streamChat({
    required String token,
    required AssistantId assistantId,
    required List<Map<String, String>> messages,
  }) async* {
    final req = http.Request('POST', _uri('/v1/chat'))
      ..headers.addAll(_headers(token: token))
      ..headers['Accept'] = 'text/event-stream'
      ..body = jsonEncode({
        'assistantId': assistantId.name,
        'stream': true,
        'messages': messages,
      });

    final streamed = await _client.send(req).timeout(const Duration(seconds: 30));
    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      final raw = await streamed.stream.bytesToString();
      String code = 'http_${streamed.statusCode}';
      String message = 'Chat request failed (${streamed.statusCode}).';
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        code = decoded['error'] as String? ?? code;
        message = decoded['message'] as String? ?? message;
      } catch (_) {}
      throw ApiException(code: code, message: message, statusCode: streamed.statusCode);
    }

    final lineStream = streamed.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter());

    await for (final line in lineStream) {
      if (!line.startsWith('data:')) continue;
      final payload = line.substring(5).trim();
      if (payload.isEmpty || payload == '[DONE]') continue;
      try {
        final json = jsonDecode(payload) as Map<String, dynamic>;
        final choices = json['choices'] as List<dynamic>?;
        if (choices != null && choices.isNotEmpty) {
          final delta = (choices.first as Map)['delta'] as Map?;
          final content = delta?['content'] as String?;
          if (content != null && content.isNotEmpty) {
            yield content;
          }
        }
      } catch (_) {
        // Skip malformed SSE keepalive frames cleanly.
      }
    }
  }

  void dispose() => _client.close();
}
